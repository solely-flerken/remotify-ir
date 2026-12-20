import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModeKey = 'settings.themeMode';

/// App settings persisted in shared preferences.
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<SettingsStore> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_themeModeKey},
      ),
    );
    return SettingsStore(prefs);
  }

  AppSettings load() {
    const defaults = AppSettings();
    return AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[_prefs.getString(_themeModeKey)] ??
          defaults.themeMode,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_themeModeKey, settings.themeMode.name);
  }
}
