import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/generation/data/anthropic_remote_generator.dart';
import 'package:remotify_ir/features/generation/data/api_key_checker.dart';
import 'package:remotify_ir/features/generation/data/api_key_store.dart';
import 'package:remotify_ir/features/generation/domain/remote_generator.dart';

final apiKeyStoreProvider = Provider<ApiKeyStore>(
  (ref) => throw UnimplementedError('overridden in main'),
);

/// The user's Anthropic API key; null when none is set.
class ApiKeyNotifier extends Notifier<String?> {
  @override
  String? build() => ref.read(apiKeyStoreProvider).initialKey;

  Future<void> save(String key) async {
    await ref.read(apiKeyStoreProvider).write(key);
    state = key;
  }

  Future<void> clear() async {
    await ref.read(apiKeyStoreProvider).delete();
    state = null;
  }
}

final apiKeyProvider = NotifierProvider<ApiKeyNotifier, String?>(
  ApiKeyNotifier.new,
);

/// Whether the AI features can be used. The only place that decides it.
final aiFeaturesAvailableProvider = Provider<bool>(
  (ref) => ref.watch(apiKeyProvider)?.isNotEmpty ?? false,
);

final apiKeyCheckerProvider = Provider.autoDispose<ApiKeyChecker>((ref) {
  final checker = ApiKeyChecker();
  ref.onDispose(checker.dispose);
  return checker;
});

final remoteGeneratorProvider = Provider<RemoteGenerator>((ref) {
  // Read, not watched: a rebuild would close the client mid-request.
  final generator = AnthropicRemoteGenerator(
    apiKey: () => ref.read(apiKeyProvider),
  );
  ref.onDispose(generator.dispose);
  return generator;
});

/// The photo picked on the New remote screen, waiting for the generating
/// screen. Held in memory only and never written to disk; it is lost on
/// process death. The generating screen reads it once with [take].
class PendingPhoto extends Notifier<Uint8List?> {
  @override
  Uint8List? build() => null;

  void set(Uint8List bytes) => state = bytes;

  /// Returns the photo and clears it, so it isn't held longer than needed.
  /// Null if there is none (e.g. the app was restarted on that route).
  Uint8List? take() {
    final bytes = state;
    state = null;
    return bytes;
  }
}

final pendingPhotoProvider = NotifierProvider<PendingPhoto, Uint8List?>(
  PendingPhoto.new,
);
