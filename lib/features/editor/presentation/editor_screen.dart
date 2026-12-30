import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/editor/editor_providers.dart';
import 'package:remotify_ir/features/editor/presentation/button_sheet.dart';
import 'package:remotify_ir/features/editor/presentation/component_palette.dart';
import 'package:remotify_ir/features/editor/presentation/refine_sheet.dart';
import 'package:remotify_ir/features/generation/generation_providers.dart';
import 'package:remotify_ir/features/generation/presentation/generation_failure_message.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/app_text_field.dart';
import 'package:remotify_ir/shared/widgets/delete_mode.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/primary_button.dart';
import 'package:remotify_ir/shared/widgets/remote_view/component_layout.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_view.dart';

class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, required this.remoteId});

  final String? remoteId;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final _name = TextEditingController();
  bool _nameFilled = false;
  bool _deleting = false;
  bool _saving = false;

  /// Waiting for Refine with AI.
  bool _refining = false;

  /// Set while the helper line reports that the last refine failed; its
  /// reason picks the message.
  Err<Object?>? _refineFailure;
  Timer? _failedTimer;
  CellBox? _preview;
  bool _previewValid = true;

  @override
  void dispose() {
    _failedTimer?.cancel();
    _name.dispose();
    super.dispose();
  }

  void _setPreview(CellBox? box, bool valid) {
    if (box == _preview && valid == _previewValid) return;
    setState(() {
      _preview = box;
      _previewValid = valid;
    });
  }

  /// Shows or hides the refine failure on the helper line; it hides by
  /// itself after a while.
  void _setRefineFailure(Err<Object?>? failure) {
    _failedTimer?.cancel();
    if (failure != null) {
      _failedTimer = Timer(
        const Duration(seconds: 6),
        () => _setRefineFailure(null),
      );
    }
    if (failure != _refineFailure) setState(() => _refineFailure = failure);
  }

  /// Hides a shown failure once the user edits.
  void _clearResult() => _setRefineFailure(null);

  void _exitDeleting() => setState(() => _deleting = false);

  Future<void> _refine() async {
    final controller = ref.read(
      editorControllerProvider(widget.remoteId).notifier,
    );
    final note = await showRefineSheet(context);
    if (note == null || !mounted) return;
    _setRefineFailure(null);
    setState(() {
      _refining = true;
      _preview = null;
      _deleting = false;
    });
    final result = await controller.refine(note: note);
    // The editor was closed or the refine cancelled meanwhile: drop it.
    if (!mounted) return;
    if (result case Err(message: refineCancelled)) return;
    setState(() => _refining = false);
    if (result case Err(:final message, :final reason) && final err) {
      if (kDebugMode) {
        debugPrint(
          'editor_screen: refine failed '
          '(${reason?.name ?? 'unknown'}): $message',
        );
      }
      _setRefineFailure(err);
    }
  }

  Future<void> _editButton(Component c, RemoteButton b) async {
    final controller = ref.read(
      editorControllerProvider(widget.remoteId).notifier,
    );
    _clearResult();
    final updated = await showButtonSheet(
      context,
      b,
      showColor: !isGhostButton(c.type, b.slot),
    );
    if (updated == null || !mounted) return;
    controller.updateButton(updated);
  }

  /// Stops waiting for the refine; its result is ignored.
  void _cancelRefine() {
    ref.read(editorControllerProvider(widget.remoteId).notifier).cancelRefine();
    setState(() => _refining = false);
  }

  /// The line under the palette: the hint, or the refine feedback.
  Widget _helperLine(bool deleting, ThemeData theme) {
    final l10n = context.l10n;
    final cs = theme.colorScheme;
    final failure = _refineFailure;
    final child = failure != null
        ? Text(
            generationFailureMessage(
              l10n,
              failure.reason,
              fallback: l10n.editorRefineFailed,
            ),
            key: const ValueKey('failed'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall!.copyWith(
              height: 1.5,
              color: cs.error,
            ),
          )
        : HelperText(
            deleting ? l10n.editorHintDelete : l10n.editorHintDrag,
            key: ValueKey(deleting),
          );
    return SizedBox(
      // Room for a failure message that needs two lines.
      height: 40,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: child,
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final saved = await ref
          .read(editorControllerProvider(widget.remoteId).notifier)
          .save();
      if (!mounted) return;
      if (saved == null) return;
      // A new remote goes straight on to Capture, if a Receiver is there and
      // a button still lacks a signal. Any other goes to its Remote screen,
      // which has its own Capture action.
      final isNew = widget.remoteId == null;
      final connected =
          ref.read(receiverProvider).state == ReceiverConnectionState.connected;
      context.goNamed(
        isNew && connected && saved.unmappedCount > 0 ? 'capture' : 'remote',
        pathParameters: {'id': saved.id},
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = editorControllerProvider(widget.remoteId);
    final async = ref.watch(provider);
    final draft = async.value;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final deleting = _deleting && (draft?.components.isNotEmpty ?? false);

    final refining = _refining;
    final canSave =
        draft != null && draft.components.isNotEmpty && !_saving && !refining;
    final canRefine =
        draft != null && ref.read(provider.notifier).canRefine && !_saving;
    final aiAvailable = ref.watch(aiFeaturesAvailableProvider);

    if (draft != null && !_nameFilled) {
      _nameFilled = true;
      _name.text = draft.name;
    }

    Widget body;
    if (draft == null) {
      body = Expanded(
        child: async.isLoading
            ? const SizedBox.shrink()
            : Center(child: HelperText(l10n.commonRemoteNotFound)),
      );
    } else {
      body = Expanded(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.editorNameLabel,
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // A minimum, so that large font sizes can grow the field.
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: AppTextField(
                      controller: _name,
                      enabled: !refining,
                      style: theme.textTheme.headlineSmall,
                      textCapitalization: TextCapitalization.words,
                      // No top padding: the name sits right under its label.
                      contentPadding: const EdgeInsets.only(
                        bottom: AppTextField.verticalPadding,
                      ),
                      onChanged: (name) {
                        _clearResult();
                        ref.read(provider.notifier).rename(name);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _Dimmed(
                      dimmed: refining,
                      opacity: 0.35,
                      child: RemoteView(
                        remote: draft,
                        mode: RemoteViewMode.edit,
                        maxScale: 0.72,
                        highlight: _preview,
                        highlightValid: _previewValid,
                        deleting: deleting,
                        onComponentLongPress: (_) {
                          _clearResult();
                          setState(() => _deleting = true);
                        },
                        onComponentDelete: (c) {
                          _clearResult();
                          if (draft.components.length == 1) _exitDeleting();
                          ref.read(provider.notifier).removeComponent(c.id);
                        },
                        onButtonEdit: _editButton,
                        onDragOver: (t, px) {
                          final p = ref
                              .read(provider.notifier)
                              .placementAt(t, px);
                          _setPreview(p?.box, p?.valid ?? false);
                        },
                        onMoveOver: (c, px) {
                          final p = ref
                              .read(provider.notifier)
                              .movePlacementAt(c, px);
                          _setPreview(p?.box, p?.valid ?? false);
                        },
                        onMoveDrop: (c, px) {
                          _clearResult();
                          ref.read(provider.notifier).moveComponent(c, px);
                          _setPreview(null, true);
                        },
                        onDragExit: () => _setPreview(null, true),
                        onDrop: (t, px) {
                          _clearResult();
                          ref.read(provider.notifier).addComponent(t, px);
                          _setPreview(null, true);
                        },
                      ),
                    ),
                  ),
                  if (refining) const Positioned.fill(child: _ScanSweep()),
                ],
              ),
            ),
            _Dimmed(
              dimmed: refining,
              opacity: 0.4,
              child: ComponentPalette(
                onDragStarted: () {
                  _clearResult();
                  _exitDeleting();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 2, 24, 22),
              child: _helperLine(deleting, theme),
            ),
          ],
        ),
      );
    }

    return DeleteModeScope(
      active: deleting,
      onExit: _exitDeleting,
      child: Scaffold(
        // The only text here is the name at the top, which a keyboard never
        // covers. So the screen keeps its size with one open: a keyboard
        // closing from the screen before must not move the palette, nor one
        // opening for the name shrink the remote.
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: l10n.editorTitle,
                leading: IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: context.pop,
                ),
                actions: refining
                    ? [
                        const SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: cs.onSurface,
                            textStyle: theme.textTheme.labelLarge,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          onPressed: _cancelRefine,
                          child: Text(
                            MaterialLocalizations.of(context).cancelButtonLabel,
                          ),
                        ),
                      ]
                    : deleting
                    ? [DeleteModeDoneButton(onPressed: _exitDeleting)]
                    : [
                        if (canRefine)
                          IconButton(
                            icon: const Icon(Icons.auto_awesome),
                            tooltip: l10n.editorRefineTitle,
                            onPressed: aiAvailable ? _refine : null,
                          ),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 4),
                          child: PrimaryButton.compact(
                            label: MaterialLocalizations.of(context)
                                .saveButtonLabel,
                            onPressed: canSave ? _save : null,
                          ),
                        ),
                      ],
              ),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

/// Fades [child] to [opacity] and blocks its touches while [dimmed].
class _Dimmed extends StatelessWidget {
  const _Dimmed({
    required this.dimmed,
    required this.opacity,
    required this.child,
  });

  final bool dimmed;
  final double opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    absorbing: dimmed,
    child: AnimatedOpacity(
      opacity: dimmed ? opacity : 1,
      duration: const Duration(milliseconds: 250),
      child: child,
    ),
  );
}

/// A soft band that glides down the area and back up, to show work in
/// progress. Doesn't take touches; hidden under reduced motion.
class _ScanSweep extends StatefulWidget {
  const _ScanSweep();

  @override
  State<_ScanSweep> createState() => _ScanSweepState();
}

class _ScanSweepState extends State<_ScanSweep>
    with SingleTickerProviderStateMixin {
  /// Band height as a share of the area.
  static const _bandShare = 0.45;

  // Glides down and back up with easing, so it never jumps or snaps.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  late final Animation<double> _sweep = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutSine,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    final primary = Theme.of(context).colorScheme.primary;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          final band = h * _bandShare;
          return ClipRect(
            child: OverflowBox(
              alignment: Alignment.topCenter,
              maxHeight: band,
              minHeight: band,
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (context, child) => Transform.translate(
                  // The band centre travels from the top edge to the bottom edge.
                  offset: Offset(0, _sweep.value * h - band / 2),
                  child: child,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        primary.withValues(alpha: 0),
                        primary.withValues(alpha: .04),
                        primary.withValues(alpha: .10),
                        primary.withValues(alpha: .04),
                        primary.withValues(alpha: 0),
                      ],
                      stops: const [0, .3, .5, .7, 1],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
