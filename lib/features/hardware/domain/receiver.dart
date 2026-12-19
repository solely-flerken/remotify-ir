import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';

enum ReceiverConnectionState { disconnected, connecting, connected, error }

/// Optional, informative greeting a Receiver sends on boot.
class ReceiverHello {
  const ReceiverHello({required this.name, this.firmware});

  final String name;
  final String? firmware;
}

enum ReceiverError {
  notSerialDevice,
  permissionDenied,
  openFailed,
  streamError,
  unknown,
}

class ReceiverException implements Exception {
  const ReceiverException(this.error, [this.message]);

  final ReceiverError error;
  final String? message;

  @override
  String toString() =>
      'ReceiverException(${error.name}${message == null ? '' : ': $message'})';
}

/// The USB IR Receiver that delivers captured patterns.
abstract interface class Receiver {
  ReceiverConnectionState get state;

  Stream<ReceiverConnectionState> get stateChanges;

  /// Patterns decoded from the Receiver, one per detected IR frame.
  Stream<IrPattern> get patterns;

  ReceiverHello? get hello;

  /// The failure behind the current [ReceiverConnectionState.error] state.
  ReceiverException? get lastError;

  /// Looks for a serial device and opens it. Never throws; failures are
  /// reported through [state] and [lastError].
  Future<void> connect();

  Future<void> disconnect();

  Future<void> dispose();
}
