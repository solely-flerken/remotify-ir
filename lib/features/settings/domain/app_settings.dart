import 'package:material_ui/material_ui.dart';

/// User-chosen app preferences. Add new fields here, then to [copyWith],
/// [==] and [hashCode].
@immutable
class AppSettings {
  const AppSettings({this.themeMode = ThemeMode.system});

  final ThemeMode themeMode;

  AppSettings copyWith({ThemeMode? themeMode}) =>
      AppSettings(themeMode: themeMode ?? this.themeMode);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings && other.themeMode == themeMode;

  @override
  int get hashCode => Object.hash(AppSettings, themeMode);
}
