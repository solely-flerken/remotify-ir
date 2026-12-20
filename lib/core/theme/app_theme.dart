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
      pageTransitionsTheme: const PageTransitionsTheme(
        // Not PredictiveBackPageTransitionsBuilder (the Android default): after a
        // back swipe it keeps the navigator in "user gesture" mode until the
        // closing animation ends, and every route ignores taps meanwhile, so a
        // quick tap on the list after going back would be dropped.
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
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
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? cs.primary
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? cs.onPrimary
                : cs.onSurface,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: cs.outline)),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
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
