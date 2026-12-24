import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:remotify_ir/app.dart';
import 'package:remotify_ir/features/settings/data/settings_store.dart';
import 'package:remotify_ir/features/settings/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsStore = await SettingsStore.create();
  final packageInfo = await PackageInfo.fromPlatform();
  runApp(
    ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(settingsStore),
        packageInfoProvider.overrideWithValue(packageInfo),
      ],
      child: const RemotifyApp(),
    ),
  );
}
