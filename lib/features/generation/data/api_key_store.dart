import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:remotify_ir/features/generation/data/anthropic_config.dart';

const _storageKey = 'anthropic_api_key';

/// The user's Anthropic API key, encrypted with the Android Keystore.
///
/// Never logs the key.
class ApiKeyStore {
  ApiKeyStore._(this._storage, this.initialKey);

  // Default options keep resetOnError, so an unreadable entry is discarded
  // instead of failing for good.
  final FlutterSecureStorage _storage;

  /// The key stored at startup; null when there was none. Not updated by
  /// [write] or [delete]: `apiKeyProvider` holds the live value.
  final String? initialKey;

  static Future<ApiKeyStore> create() async {
    const storage = FlutterSecureStorage();
    String? key;
    try {
      key = await storage.read(key: _storageKey);
    } catch (e) {
      _log('read failed: ${e.runtimeType}');
    }
    if (key != null && key.isEmpty) key = null;
    // Debug builds start with the build-time key if none is stored.
    if (kDebugMode && key == null && anthropicApiKey.isNotEmpty) {
      try {
        await storage.write(key: _storageKey, value: anthropicApiKey);
        key = anthropicApiKey;
      } catch (e) {
        _log('seed failed: ${e.runtimeType}');
      }
    }
    return ApiKeyStore._(storage, key);
  }

  Future<void> write(String key) =>
      _storage.write(key: _storageKey, value: key);

  Future<void> delete() => _storage.delete(key: _storageKey);

  static void _log(String m) {
    if (kDebugMode) debugPrint('ApiKeyStore: $m');
  }
}
