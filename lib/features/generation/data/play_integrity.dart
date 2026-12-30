import 'package:flutter/services.dart';
import 'package:remotify_ir/features/generation/data/gateway_config.dart';

/// The device identifier or an integrity token couldn't be obtained.
class PlayIntegrityException implements Exception {
  const PlayIntegrityException({required this.code, this.message});

  final String code;
  final String? message;

  /// Whether trying again later may work.
  bool get isTransient => code == 'INTEGRITY_UNAVAILABLE';

  @override
  String toString() => 'PlayIntegrityException($code, $message)';
}

/// Play Integrity via `IntegrityChannel.kt`. Never log its values.
class PlayIntegrity {
  static const _channel = MethodChannel('remotify_ir/integrity');

  String? _deviceId;

  /// A hash that stays the same for this app on this device.
  Future<String> deviceId() async => _deviceId ??= await _invoke('deviceId');

  Future<void> prepare() async {
    try {
      await _channel.invokeMethod<void>('prepare', {
        'cloudProjectNumber': playCloudProjectNumber,
      });
    } on PlatformException {
      // token() prepares again.
    }
  }

  Future<String> token(String requestHash) => _invoke('token', {
    'cloudProjectNumber': playCloudProjectNumber,
    'requestHash': requestHash,
  });

  Future<String> _invoke(String method, [Map<String, Object?>? args]) async {
    try {
      return (await _channel.invokeMethod<String>(method, args))!;
    } on PlatformException catch (e) {
      throw PlayIntegrityException(code: e.code, message: e.message);
    }
  }
}
