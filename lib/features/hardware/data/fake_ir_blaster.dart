import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:remotify_ir/features/hardware/domain/ir_blaster.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';

/// Simulated IR Blaster that records what it "sends".
class FakeIrBlaster implements IrBlaster {
  FakeIrBlaster({this.hasEmitter = true});

  bool hasEmitter;

  final _sent = StreamController<IrPattern>.broadcast();
  int _sentCount = 0;

  Stream<IrPattern> get sent => _sent.stream;

  int get sentCount => _sentCount;

  @override
  Future<bool> hasIrEmitter() async => hasEmitter;

  @override
  Future<void> transmit(IrPattern pattern, {bool toggle = false}) async {
    if (!hasEmitter) {
      throw const IrBlasterException(
        IrBlasterError.noEmitter,
        'Fake emitter disabled',
      );
    }
    final pulses = pattern.pulsesFor(toggle: toggle);
    if (pulses.isEmpty || pulses.any((p) => p <= 0)) {
      throw const IrBlasterException(IrBlasterError.invalidArgument);
    }
    await Future<void>.delayed(
      Duration(microseconds: pulses.fold(0, (a, b) => a + b)),
    );
    _sentCount++;
    if (!_sent.isClosed) {
      _sent.add(IrPattern(pulses, carrierHz: pattern.carrierHz));
    }
    if (kDebugMode) {
      debugPrint('FakeIrBlaster: sent ${pulses.length} entries');
    }
  }

  @override
  Future<List<(int, int)>> carrierFrequencies() async {
    if (!hasEmitter) {
      throw const IrBlasterException(
        IrBlasterError.noEmitter,
        'Fake emitter disabled',
      );
    }
    return const [(30000, 60000)];
  }

  Future<void> dispose() => _sent.close();
}
