import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:remotify_ir/features/settings/data/settings_store.dart';
import 'package:remotify_ir/features/settings/domain/app_settings.dart';

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('overridden in main'),
);

final packageInfoProvider = Provider<PackageInfo>(
  (ref) => throw UnimplementedError('overridden in main'),
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsStoreProvider).load();

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    unawaited(ref.read(settingsStoreProvider).save(state));
  }

  void setLocale(Locale? locale) {
    state = state.copyWith(locale: () => locale);
    unawaited(ref.read(settingsStoreProvider).save(state));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
