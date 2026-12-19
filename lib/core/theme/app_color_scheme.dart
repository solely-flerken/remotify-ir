import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_palette.dart';

const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppPalette.charcoal,
  onPrimary: AppPalette.white,
  secondary: AppPalette.muted,
  onSecondary: AppPalette.white,
  tertiary: AppPalette.red,
  onTertiary: AppPalette.white,
  tertiaryContainer: AppPalette.redLight,
  onTertiaryContainer: AppPalette.red,
  error: AppPalette.red,
  onError: AppPalette.white,
  errorContainer: AppPalette.redLight,
  onErrorContainer: AppPalette.red,
  surface: AppPalette.white,
  onSurface: AppPalette.ink,
  onSurfaceVariant: AppPalette.muted,
  outline: AppPalette.faint,
  outlineVariant: Color(0x66A6A6A6),
  inverseSurface: AppPalette.charcoal,
  onInverseSurface: AppPalette.white,
  surfaceTint: Colors.transparent,
);
