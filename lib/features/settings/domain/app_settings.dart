import 'package:material_ui/material_ui.dart';

/// User-chosen app preferences. Add new fields here, then to [copyWith],
/// [==] and [hashCode].
@immutable
class AppSettings {
  const AppSettings({this.themeMode = ThemeMode.system, this.locale});

  final ThemeMode themeMode;

  /// The language to show the app in, or null to follow the phone language.
  final Locale? locale;

  /// [locale] is a getter so it can be set back to null (system).
  AppSettings copyWith({ThemeMode? themeMode, ValueGetter<Locale?>? locale}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        locale: locale != null ? locale() : this.locale,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          other.themeMode == themeMode &&
          other.locale == locale;

  @override
  int get hashCode => Object.hash(AppSettings, themeMode, locale);
}
