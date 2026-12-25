import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';

/// Access to the device's infrared emitter.
abstract interface class IrBlaster {
  /// Whether the device has an IR emitter.
  Future<bool> hasIrEmitter();

  /// Emits [pattern] once; see [IrPattern.pulsesFor] for [toggle].
  Future<void> transmit(IrPattern pattern, {bool toggle = false});

  /// Carrier frequency ranges (Hz) supported by the emitter.
  Future<List<(int min, int max)>> carrierFrequencies();
}

enum IrBlasterError {
  noEmitter,
  invalidArgument,
  permissionDenied,
  transmitFailed,
  unknown,
}

class IrBlasterException implements Exception {
  const IrBlasterException(this.error, [this.message]);

  final IrBlasterError error;
  final String? message;

  @override
  String toString() =>
      'IrBlasterException(${error.name}${message == null ? '' : ': $message'})';
}
