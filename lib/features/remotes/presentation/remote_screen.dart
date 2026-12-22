import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/haptics.dart';
import 'package:remotify_ir/features/hardware/domain/ir_blaster.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';
import 'package:remotify_ir/features/hardware/ir_blaster_provider.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';
import 'package:remotify_ir/features/remotes/presentation/hold_to_send.dart';
import 'package:remotify_ir/features/remotes/presentation/send_indicator.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/inline_alert.dart';
import 'package:remotify_ir/shared/widgets/primary_button.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_button_view.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_view.dart';

class RemoteScreen extends ConsumerStatefulWidget {
  const RemoteScreen({super.key, required this.remoteId});

  final String remoteId;

  @override
  ConsumerState<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends ConsumerState<RemoteScreen> {
  late final HoldToSend _sender;
  late final AppLifecycleListener _lifecycle;
  final _sent = ValueNotifier<int>(0);
  bool _noEmitter = false;

  @override
  void initState() {
    super.initState();
    _sender = HoldToSend(
      ref.read(irBlasterProvider),
      // A send can still be in flight when the screen closes.
      onSent: () {
        if (mounted) _sent.value++;
      },
      onError: (e) {
        if (e.error == IrBlasterError.noEmitter && mounted) {
          setState(() => _noEmitter = true);
        }
      },
    );
    _lifecycle = AppLifecycleListener(onInactive: _sender.stop);
  }

  @override
  void dispose() {
    _sender.dispose();
    _lifecycle.dispose();
    _sent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(remoteProvider(widget.remoteId));
    final remote = async.value;
    final showBanner =
        _noEmitter || ref.watch(irEmitterAvailableProvider).value == false;

    final unmapped = remote != null && remote.isFullyUnmapped;
    // Some buttons without a signal: a hint only. All of them: the capture
    // prompt.
    final hasUnmapped = remote != null && remote.unmappedCount > 0;
    final connected =
        (ref.watch(receiverStateProvider).value ??
            ref.watch(receiverProvider).state) ==
        ReceiverConnectionState.connected;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: remote?.name ?? '',
              leading: IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: l10n.remoteBack,
                onPressed: context.pop,
              ),
              actions: remote == null
                  ? const []
                  : [
                      if (!unmapped) SendIndicator(listenable: _sent),
                      // Disabled without a Receiver: Capture can't start.
                      IconButton(
                        icon: const Icon(Icons.settings_remote_outlined),
                        tooltip: l10n.remoteCaptureButtons,
                        onPressed: connected
                            ? () => context.pushNamed(
                                'capture',
                                pathParameters: {'id': widget.remoteId},
                              )
                            : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: l10n.remoteEdit,
                        onPressed: () => context.pushNamed(
                          'editRemote',
                          pathParameters: {'id': widget.remoteId},
                        ),
                      ),
                    ],
            ),
            if (showBanner)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: InlineAlert(l10n.remoteNoBlaster),
              ),
            Expanded(
              child: async.isLoading && remote == null
                  ? const SizedBox.shrink()
                  : remote == null
                  ? Center(child: HelperText(l10n.commonRemoteNotFound))
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        child: RemoteView(
                          remote: remote,
                          // Grows to fill the space; also the max zoom for big remotes.
                          maxScale: 1.2,
                          mode: unmapped
                              ? RemoteViewMode.unmapped
                              : RemoteViewMode.use,
                          // Unmapped buttons look as they do in Capture
                          // (waiting), so it's clear they send nothing.
                          buttonStateOf: (b) => b.isMapped
                              ? ButtonVisualState.normal
                              : ButtonVisualState.waiting,
                          onButtonPressStart: unmapped
                              ? null
                              : (b) {
                                  if (b.pattern == null) {
                                    Haptics.failure();
                                    return;
                                  }
                                  Haptics.success();
                                  if (!showBanner) _sender.start(b.pattern!);
                                },
                          onButtonPressEnd: unmapped
                              ? null
                              : (_) => _sender.stop(),
                        ),
                      ),
                    ),
            ),
            if (hasUnmapped && !unmapped)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: HelperText(l10n.remoteUnmappedHint),
              ),
            if (unmapped)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!connected) ...[
                      InlineAlert(l10n.remoteNoReceiver),
                      const SizedBox(height: 8),
                    ],
                    PrimaryButton(
                      label: l10n.remoteCaptureButtons,
                      onPressed: connected
                          ? () => context.pushNamed(
                              'capture',
                              pathParameters: {'id': widget.remoteId},
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    HelperText(
                      connected
                          ? l10n.remoteNoSignalHint
                          : l10n.remotePlugInReceiver,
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
