import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/capture/domain/capture_session.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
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
    final sub = ref.read(receiverProvider).patterns.listen(_onPattern);
    ref.onDispose(sub.cancel);
    return CaptureSession.start(remote);
  }

  void _onPattern(IrPattern p) {
    final s = state.value;
    if (s == null) return;
    final step = s.onPattern(p, DateTime.now());
    switch (step.outcome) {
      case CaptureOutcome.accepted:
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
        state = AsyncData(step.session);
      case CaptureOutcome.inactive:
      case CaptureOutcome.invalid:
      case CaptureOutcome.debounced:
        break;
    }
  }

  void skip() {
    final s = state.value;
    if (s != null) state = AsyncData(s.skip());
  }

  void finish() {
    final s = state.value;
    if (s != null) state = AsyncData(s.finish());
  }
}

final captureControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CaptureController, CaptureSession?, String>(CaptureController.new);
