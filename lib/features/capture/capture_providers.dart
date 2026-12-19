import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/capture/domain/capture_session.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';

/// Runs a [CaptureSession] against the Receiver's patterns and saves the
/// remote after each accepted step.
class CaptureController extends AsyncNotifier<CaptureSession?> {
  CaptureController(this.remoteId);

  final String remoteId;

  @override
  Future<CaptureSession?> build() async {
    final remote = await ref
        .read(remoteRepositoryProvider)
        .watch(remoteId)
        .first;
    if (!ref.mounted || remote == null) return null;
    final receiver = ref.read(receiverProvider);
    final patternSub = receiver.patterns.listen(_onPattern);
    final stateSub = receiver.stateChanges.listen((s) {
      if (s != ReceiverConnectionState.connected) _cancel();
    });
    ref.onDispose(() {
      patternSub.cancel();
      stateSub.cancel();
    });
    final session = CaptureSession.start(remote);
    return receiver.state == ReceiverConnectionState.connected
        ? session
        : session.cancel();
  }

  void _cancel() {
    final s = state.value;
    if (s != null && s.isActive) state = AsyncData(s.cancel());
  }

  void _onPattern(IrPattern p) {
    final s = state.value;
    if (s == null) return;
    final step = s.onPattern(p, DateTime.now());
    switch (step.outcome) {
      case CaptureOutcome.accepted:
        // Felt, not seen: the user is looking at the physical remote.
        unawaited(HapticFeedback.lightImpact());
        state = AsyncData(step.session);
        unawaited(
          ref
              .read(remoteRepositoryProvider)
              .save(step.session.remote)
              .catchError((Object e) {
                if (kDebugMode) debugPrint('capture save failed: $e');
                return step.session.remote;
              }),
        );
      case CaptureOutcome.conflict:
        unawaited(_buzzTwice());
        state = AsyncData(step.session);
      case CaptureOutcome.inactive:
      case CaptureOutcome.invalid:
      case CaptureOutcome.debounced:
        break;
    }
  }

  /// A wrong press: two strong pulses, distinct from the single light one.
  static Future<void> _buzzTwice() async {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await HapticFeedback.heavyImpact();
  }

  void skip() {
    final s = state.value;
    if (s != null) state = AsyncData(s.skip());
  }

  void select(String buttonId) {
    final s = state.value;
    if (s != null) state = AsyncData(s.select(buttonId));
  }

  void finish() {
    final s = state.value;
    if (s != null) state = AsyncData(s.finish());
  }
}

final captureControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CaptureController, CaptureSession?, String>(CaptureController.new);
