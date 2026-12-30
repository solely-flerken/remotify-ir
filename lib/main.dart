import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:remotify_ir/app.dart';
import 'package:remotify_ir/features/generation/data/api_key_store.dart';
import 'package:remotify_ir/features/generation/data/free_quota_store.dart';
import 'package:remotify_ir/features/generation/generation_providers.dart';
import 'package:remotify_ir/features/settings/data/settings_store.dart';
import 'package:remotify_ir/features/settings/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (settingsStore, apiKeyStore, freeQuotaStore, packageInfo) = await (
    SettingsStore.create(),
    ApiKeyStore.create(),
    FreeQuotaStore.create(),
    PackageInfo.fromPlatform(),
  ).wait;
  runApp(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(settingsStore),
        apiKeyStoreProvider.overrideWithValue(apiKeyStore),
        freeQuotaStoreProvider.overrideWithValue(freeQuotaStore),
        packageInfoProvider.overrideWithValue(packageInfo),
      ],
      child: const RemotifyApp(),
    ),
  );
}
