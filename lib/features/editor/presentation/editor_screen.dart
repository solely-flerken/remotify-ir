import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/editor/editor_providers.dart';
import 'package:remotify_ir/features/editor/presentation/component_palette.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/primary_button.dart';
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
  CellBox? _preview;
  bool _previewValid = true;

  @override
  void dispose() {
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

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final saved = await ref
          .read(editorControllerProvider(widget.remoteId).notifier)
          .save();
      if (!mounted) return;
      if (saved == null) return;
      // A new remote goes straight on to Capture (if a Receiver is there);
      // saving an existing one just returns to its Remote screen, which has
      // its own Capture action.
      final isNew = widget.remoteId == null;
      final connected =
          ref.read(receiverProvider).state == ReceiverConnectionState.connected;
      context.goNamed(
        isNew && connected ? 'capture' : 'remote',
        pathParameters: {'id': saved.id},
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = editorControllerProvider(widget.remoteId);
    final async = ref.watch(provider);
    final draft = async.value;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final deleting = _deleting && (draft?.components.isNotEmpty ?? false);

    final canSave = draft != null && draft.components.isNotEmpty && !_saving;

    if (draft != null && !_nameFilled) {
      _nameFilled = true;
      _name.text = draft.name;
    }

    Widget body;
    if (draft == null) {
      body = Expanded(
        child: async.isLoading
            ? const SizedBox.shrink()
            : const Center(child: HelperText('Remote not found')),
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
                    'Name',
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _name,
                      style: theme.textTheme.headlineSmall,
                      textCapitalization: TextCapitalization.words,
                      onChanged: ref.read(provider.notifier).rename,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: RemoteView(
                remote: draft,
                mode: RemoteViewMode.edit,
                maxScale: 0.72,
                highlight: _preview,
                highlightValid: _previewValid,
                deleting: deleting,
                onComponentLongPress: (_) => setState(() => _deleting = true),
                onComponentDelete: (c) {
                  if (draft.components.length == 1) {
                    setState(() => _deleting = false);
                  }
                  ref.read(provider.notifier).removeComponent(c.id);
                },
                onDragOver: (t, px) {
                  final p = ref.read(provider.notifier).placementAt(t, px);
                  _setPreview(p?.box, p?.valid ?? false);
                },
                onMoveOver: (c, px) {
                  final p = ref.read(provider.notifier).movePlacementAt(c, px);
                  _setPreview(p?.box, p?.valid ?? false);
                },
                onMoveDrop: (c, px) {
                  ref.read(provider.notifier).moveComponent(c, px);
                  _setPreview(null, true);
                },
                onDragExit: () => _setPreview(null, true),
                onDrop: (t, px) {
                  ref.read(provider.notifier).addComponent(t, px);
                  _setPreview(null, true);
                },
              ),
            ),
            ComponentPalette(
              onDragStarted: () => setState(() => _deleting = false),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              child: HelperText(
                deleting
                    ? 'Tap × to delete a component'
                    : 'Drag to add or move · pinch to zoom',
              ),
            ),
          ],
        ),
      );
    }

    return PopScope(
      canPop: !deleting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _deleting = false);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(
                title: 'Edit remote',
                leading: IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Back',
                  onPressed: context.pop,
                ),
                actions: deleting
                    ? [
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: cs.error,
                            textStyle: theme.textTheme.labelLarge,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          onPressed: () => setState(() => _deleting = false),
                          child: const Text('Done'),
                        ),
                      ]
                    : [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 4),
                          child: PrimaryButton.compact(
                            label: 'Save',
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
