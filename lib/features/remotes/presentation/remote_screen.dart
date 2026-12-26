import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/haptics.dart';
import 'package:remotify_ir/features/hardware/domain/ir_blaster.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';
import 'package:remotify_ir/features/hardware/ir_blaster_provider.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';
import 'package:remotify_ir/features/irdb/domain/ir_button_mapping.dart';
import 'package:remotify_ir/features/irdb/domain/ir_database.dart';
import 'package:remotify_ir/features/irdb/domain/ir_names.dart';
import 'package:remotify_ir/features/irdb/irdb_providers.dart';
import 'package:remotify_ir/features/irdb/presentation/ir_device_search.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/presentation/hold_to_send.dart';
import 'package:remotify_ir/features/remotes/presentation/send_indicator.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/inline_alert.dart';
import 'package:remotify_ir/shared/widgets/outline_button.dart';
import 'package:remotify_ir/shared/widgets/primary_button.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_button_view.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_view.dart';
import 'package:remotify_ir/shared/widgets/smooth_swap.dart';
import 'package:remotify_ir/shared/widgets/status_notice.dart';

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
  final _status = StatusNoticeController();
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
    _status.dispose();
    super.dispose();
  }

  /// Lets the user pick a device from the IR database, then gives every
  /// button it has a code for that code's signal, replacing any signal the
  /// button had. Says how many got one, with an undo.
  Future<void> _mapFromDatabase(Remote remote) async {
    final IrDeviceFit fit = (
      buttons: remote.buttonCount,
      fills: (codeSet) => namedButtonCount(remote, codeSet),
    );
    final device = await context.pushNamed<IrDevice>(
      'devicePicker',
      extra: fit,
    );
    if (device == null || !mounted) return;
    // Loaded already: the picker only returns a device once it has the
    // database, which stays loaded.
    final database = await ref.read(irDatabaseProvider.future);
    if (!mounted) return;
    final signals = signalsFor(remote, database.codeSets[device.set]);
    final previous = {
      for (final b in remote.allButtons)
        if (signals.containsKey(b.id)) b.id: b.pattern,
    };
    final l10n = context.l10n;
    await _saveAndShow(
      remote.withSignals(signals),
      StatusMessage(
        title: deviceName(device),
        text: l10n.remoteMappedFromDatabase(signals.length, remote.buttonCount),
        action: (
          label: l10n.commonUndo,
          onPressed: () => _undoMapping(previous),
        ),
      ),
      failedTitle: l10n.remoteMapFailedTitle,
    );
  }

  /// Gives the buttons in [previous] back the signals they had before a
  /// mapping. Applied to the remote as it is now, so changes made since to
  /// other buttons stay.
  Future<void> _undoMapping(Map<String, IrPattern?> previous) async {
    final current = ref.read(remoteProvider(widget.remoteId)).value;
    if (current == null) return;
    final l10n = context.l10n;
    await _saveAndShow(
      current.withSignals(previous),
      StatusMessage(
        title: l10n.remoteMapUndone,
        text: l10n.remoteMapUndoneText,
      ),
      failedTitle: l10n.remoteMapUndoFailed,
    );
  }

  /// Saves [remote] and shows [done], or a notice titled [failedTitle] if
  /// the save fails. The remote shows its change as soon as the save
  /// starts, so [done] shows then too rather than after the file is
  /// written.
  Future<void> _saveAndShow(
    Remote remote,
    StatusMessage done, {
    required String failedTitle,
  }) async {
    final failedText = context.l10n.remoteMapFailed;
    final saving = ref.read(remoteRepositoryProvider).save(remote);
    _status.show(done);
    try {
      await saving;
    } on Exception {
      if (!mounted) return;
      _status.show(
        StatusMessage(
          title: failedTitle,
          text: failedText,
          tone: StatusTone.error,
        ),
      );
    }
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
      // Nothing here takes text, so a keyboard still closing from the screen
      // before must not resize the remote.
      resizeToAvoidBottomInset: false,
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
                      // Without any signal, the buttons below the remote
                      // offer Capture and Map from database instead.
                      if (!unmapped) ...[
                        SendIndicator(listenable: _sent),
                        // Disabled without a Receiver: Capture can't start.
                        IconButton(
                          icon: const Icon(Icons.settings_remote_outlined),
                          tooltip: l10n.remoteCaptureButtons,
                          onPressed: connected ? _openCapture : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.manage_search),
                          tooltip: l10n.remoteMapFromDatabase,
                          onPressed: () => _mapFromDatabase(remote),
                        ),
                      ],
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
            SmoothSwap(
              child: showBanner
                  ? Padding(
                      key: const ValueKey('noBlaster'),
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                      child: InlineAlert(l10n.remoteNoBlaster),
                    )
                  : null,
            ),
            StatusNotice(controller: _status),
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
            // Mapping or capturing changes which of these shows; the swap
            // keeps the remote above from jumping.
            SmoothSwap(
              alignment: Alignment.bottomCenter,
              child: unmapped
                  ? _actions(remote, connected: connected)
                  : hasUnmapped
                  ? Padding(
                      key: const ValueKey('unmappedHint'),
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                      child: HelperText(l10n.remoteUnmappedHint),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  void _openCapture() =>
      context.pushNamed('capture', pathParameters: {'id': widget.remoteId});

  /// What a remote without any signal offers below it: ways to get signals.
  Widget _actions(Remote remote, {required bool connected}) {
    final l10n = context.l10n;
    return Padding(
      key: const ValueKey('actions'),
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.remoteCaptureButtons,
            onPressed: connected ? _openCapture : null,
          ),
          const SizedBox(height: 10),
          // Needs no Receiver, so it's the way on without one.
          OutlineButton(
            label: l10n.remoteMapFromDatabase,
            icon: Icons.manage_search,
            onPressed: () => _mapFromDatabase(remote),
          ),
          const SizedBox(height: 12),
          HelperText(
            connected ? l10n.remoteNoSignalHint : l10n.remotePlugInReceiver,
          ),
        ],
      ),
    );
  }
}
