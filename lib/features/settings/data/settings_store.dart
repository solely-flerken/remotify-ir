import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/settings/domain/app_settings.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModeKey = 'settings.themeMode';
const _localeKey = 'settings.locale';

/// App settings persisted in shared preferences.
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<SettingsStore> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_themeModeKey, _localeKey},
      ),
    );
    return SettingsStore(prefs);
  }

  AppSettings load() {
    const defaults = AppSettings();
    final localeTag = _prefs.getString(_localeKey);
    return AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[_prefs.getString(_themeModeKey)] ??
          defaults.themeMode,
      locale: AppLocalizations.supportedLocales
          .where((l) => l.toLanguageTag() == localeTag)
          .firstOrNull,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_themeModeKey, settings.themeMode.name);
    final locale = settings.locale;
    if (locale == null) {
      await _prefs.remove(_localeKey);
    } else {
      await _prefs.setString(_localeKey, locale.toLanguageTag());
    }
  }
}
