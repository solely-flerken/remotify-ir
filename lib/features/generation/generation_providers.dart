import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/generation/data/anthropic_remote_generator.dart';
import 'package:remotify_ir/features/generation/data/api_key_checker.dart';
import 'package:remotify_ir/features/generation/data/api_key_store.dart';
import 'package:remotify_ir/features/generation/data/free_quota_store.dart';
import 'package:remotify_ir/features/generation/data/gateway_config.dart';
import 'package:remotify_ir/features/generation/data/generation_route.dart';
import 'package:remotify_ir/features/generation/data/play_integrity.dart';
import 'package:remotify_ir/features/generation/domain/free_quota.dart';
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

/// Null while no Gateway is configured.
final gatewayRouteProvider = Provider<GatewayRoute?>((ref) {
  if (!gatewayConfigured) return null;
  final route = GatewayRoute(PlayIntegrity());
  ref.onDispose(route.dispose);
  return route;
});

/// Where generations go: an own key wins over the Gateway. Null when neither.
final generationRouteProvider = Provider<GenerationRoute?>((ref) {
  final apiKey = ref.watch(apiKeyProvider);
  if (apiKey != null && apiKey.isNotEmpty) return OwnKeyRoute(apiKey);
  return ref.watch(gatewayRouteProvider);
});

/// The last reported Free Quota, kept across restarts; unused until one is
/// reported. Null without a Gateway.
class FreeQuotaNotifier extends Notifier<FreeQuota?> {
  @override
  FreeQuota? build() {
    final route = ref.watch(gatewayRouteProvider);
    if (route == null) return null;
    final reports = route.quotaReports.listen(_report);
    ref.onDispose(reports.cancel);
    final stored = ref.read(freeQuotaStoreProvider).load();
    final now = DateTime.now();
    return stored != null && stored.resetsAt.isAfter(now)
        ? stored
        : FreeQuota.unused(freeQuotaMonthlyLimit, now);
  }

  void _report(FreeQuota quota) {
    state = quota;
    unawaited(ref.read(freeQuotaStoreProvider).save(quota));
  }
}

final freeQuotaStoreProvider = Provider<FreeQuotaStore>(
  (ref) => throw UnimplementedError('overridden in main'),
);

final freeQuotaProvider = NotifierProvider<FreeQuotaNotifier, FreeQuota?>(
  FreeQuotaNotifier.new,
);

/// Whether photos and Refine can be used.
final aiFeaturesAvailableProvider = Provider<bool>(
  (ref) => switch (ref.watch(generationRouteProvider)) {
    null => false,
    OwnKeyRoute() => true,
    GatewayRoute() => !(ref.watch(freeQuotaProvider)?.isExhausted ?? false),
  },
);

final apiKeyCheckerProvider = Provider.autoDispose<ApiKeyChecker>((ref) {
  final checker = ApiKeyChecker();
  ref.onDispose(checker.dispose);
  return checker;
});

final remoteGeneratorProvider = Provider<RemoteGenerator>((ref) {
  // Read, not watched: a rebuild would close the client mid-request.
  final generator = AnthropicRemoteGenerator(
    route: () => ref.read(generationRouteProvider),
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
