import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/features/capture/capture_providers.dart';
import 'package:remotify_ir/features/capture/domain/capture_session.dart';
import 'package:remotify_ir/features/debug/presentation/fake_capture_bar.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/capture_progress_bar.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/inline_alert.dart';
import 'package:remotify_ir/shared/widgets/outline_button.dart';
import 'package:remotify_ir/shared/widgets/primary_button.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_button_view.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_view.dart';

class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key, required this.remoteId});

  final String remoteId;

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  bool _left = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = widget.remoteId;
    final provider = captureControllerProvider(id);
    ref.listen(provider, (_, next) {
      final s = next.value;
      if (s != null && s.status != CaptureStatus.capturing && !_left) {
        _left = true;
        context.pop();
      }
    });
    final async = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final session = async.value;
    final cs = Theme.of(context).colorScheme;
    final mono = MonoTextTheme.of(context);
    final conflict = session?.conflict;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: l10n.captureTitle,
              showSeparator: false,
              leading: IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.captureStopTooltip,
                onPressed: notifier.finish,
              ),
              actions: session == null
                  ? const []
                  : [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 12),
                        child: Text(
                          '${session.position} / ${session.total}',
                          style: mono.body.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
              bottom: session == null
                  ? null
                  : CaptureProgressBar(
                      value: session.total == 0
                          ? 1
                          : session.doneCount / session.total,
                    ),
            ),
            if (session == null)
              Expanded(
                child: async.isLoading
                    ? const SizedBox.shrink()
                    : Center(child: HelperText(l10n.commonRemoteNotFound)),
              )
            else
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: RemoteView(
                      remote: session.remote,
                      mode: conflict == null
                          ? RemoteViewMode.capture
                          : RemoteViewMode.warning,
                      maxScale: 0.78,
                      onButtonTap: (b) => notifier.select(b.id),
                      buttonStateOf: (b) => b.id == conflict?.buttonId
                          ? ButtonVisualState.conflict
                          : switch (session.markOf(b.id)) {
                              // Already has a signal (from an earlier
                              // Capture, or kept when skipped): dark, as on
                              // the Remote screen. Outlined = no signal yet.
                              CaptureMark.waiting || CaptureMark.skipped
                                  when b.isMapped =>
                                ButtonVisualState.captured,
                              CaptureMark.waiting => ButtonVisualState.waiting,
                              CaptureMark.current => ButtonVisualState.current,
                              CaptureMark.captured =>
                                ButtonVisualState.captured,
                              CaptureMark.skipped => ButtonVisualState.skipped,
                            },
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (conflict != null) ...[
                    InlineAlert(l10n.captureConflict(conflict.number)),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    l10n.capturePressHighlighted,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      // One slot: Clear while the current button has a signal,
                      // Undo while it is the button just cleared.
                      if (session?.lastCleared != null) ...[
                        _SquareIconButton(
                          icon: Icons.undo,
                          tooltip: l10n.captureUndoClearTooltip,
                          color: cs.onSurface,
                          onPressed: notifier.undoClear,
                        ),
                        const SizedBox(width: 8),
                      ] else if (session?.canClear ?? false) ...[
                        _SquareIconButton(
                          icon: Icons.delete_outline,
                          tooltip: l10n.captureClearSignalTooltip,
                          color: cs.error,
                          onPressed: notifier.clear,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: OutlineButton(
                          // After a clear the button is dealt with: move on.
                          label: session?.lastCleared != null
                              ? l10n.captureNext
                              : l10n.captureSkip,
                          height: 48,
                          onPressed: notifier.skip,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: PrimaryButton(
                          label: l10n.captureFinish,
                          height: 48,
                          onPressed: notifier.finish,
                        ),
                      ),
                    ],
                  ),
                  if (fakeHardware)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: FakeCaptureBar(remoteId: id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Square outlined icon button in [color], sized to the action row.
class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 48,
      child: Tooltip(
        message: tooltip,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            backgroundColor: cs.surface,
            side: BorderSide(color: color, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(48),
            splashFactory: NoSplash.splashFactory,
            elevation: 0,
          ),
          onPressed: onPressed,
          child: Icon(icon, size: 22),
        ),
      ),
    );
  }
}
