import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/app.dart';
import 'package:remotify_ir/features/settings/data/settings_store.dart';
import 'package:remotify_ir/features/settings/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsStore = await SettingsStore.create();
  runApp(
    ProviderScope(
      overrides: [settingsStoreProvider.overrideWithValue(settingsStore)],
      child: const RemotifyApp(),
    ),
  );
}
