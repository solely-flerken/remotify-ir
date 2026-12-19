import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_color_scheme.dart';
import 'package:remotify_ir/core/theme/app_palette.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/core/theme/app_text_theme.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(lightColorScheme);

  static ThemeData _build(ColorScheme cs) {
    final textTheme = buildTextTheme(cs);
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      fontFamily: 'Geist',
      scaffoldBackgroundColor: cs.surface,
      textTheme: textTheme,
      extensions: [MonoTextTheme.from(cs), RemoteColors.from(cs)],
      inputDecorationTheme: const InputDecorationTheme(
        isDense: true,
        contentPadding: EdgeInsets.zero,
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: AppPalette.underline),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppPalette.underline),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppPalette.underline),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
      ),
    );
  }
}
