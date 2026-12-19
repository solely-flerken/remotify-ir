import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_palette.dart';

class RemoteColors extends ThemeExtension<RemoteColors> {
  const RemoteColors({
    required this.buttonFill,
    required this.onButton,
    required this.okFill,
    required this.powerFill,
    required this.ringFill,
    required this.ringLabel,
    required this.keyRed,
    required this.keyGreen,
    required this.keyYellow,
    required this.keyBlue,
    required this.gridDot,
    required this.dropOutline,
    required this.dropOutlineInvalid,
  });

  factory RemoteColors.from(ColorScheme cs) => RemoteColors(
    buttonFill: cs.primary,
    onButton: cs.onPrimary,
    okFill: AppPalette.graphite,
    powerFill: cs.tertiary,
    ringFill: AppPalette.charcoal,
    ringLabel: cs.outline,
    keyRed: AppPalette.red,
    keyGreen: AppPalette.keyGreen,
    keyYellow: AppPalette.keyYellow,
    keyBlue: AppPalette.keyBlue,
    gridDot: cs.onSurface.withValues(alpha: 0.28),
    dropOutline: cs.primary,
    dropOutlineInvalid: cs.error,
  );

  final Color buttonFill;
  final Color onButton;
  final Color okFill;
  final Color powerFill;
  final Color ringFill;
  final Color ringLabel;
  final Color keyRed;
  final Color keyGreen;
  final Color keyYellow;
  final Color keyBlue;
  final Color gridDot;
  final Color dropOutline;
  final Color dropOutlineInvalid;

  static RemoteColors of(BuildContext context) =>
      Theme.of(context).extension<RemoteColors>()!;

  @override
  RemoteColors copyWith({
    Color? buttonFill,
    Color? onButton,
    Color? okFill,
    Color? powerFill,
    Color? ringFill,
    Color? ringLabel,
    Color? keyRed,
    Color? keyGreen,
    Color? keyYellow,
    Color? keyBlue,
    Color? gridDot,
    Color? dropOutline,
    Color? dropOutlineInvalid,
  }) => RemoteColors(
    buttonFill: buttonFill ?? this.buttonFill,
    onButton: onButton ?? this.onButton,
    okFill: okFill ?? this.okFill,
    powerFill: powerFill ?? this.powerFill,
    ringFill: ringFill ?? this.ringFill,
    ringLabel: ringLabel ?? this.ringLabel,
    keyRed: keyRed ?? this.keyRed,
    keyGreen: keyGreen ?? this.keyGreen,
    keyYellow: keyYellow ?? this.keyYellow,
    keyBlue: keyBlue ?? this.keyBlue,
    gridDot: gridDot ?? this.gridDot,
    dropOutline: dropOutline ?? this.dropOutline,
    dropOutlineInvalid: dropOutlineInvalid ?? this.dropOutlineInvalid,
  );

  @override
  RemoteColors lerp(ThemeExtension<RemoteColors>? other, double t) {
    if (other is! RemoteColors) return this;
    return RemoteColors(
      buttonFill: Color.lerp(buttonFill, other.buttonFill, t)!,
      onButton: Color.lerp(onButton, other.onButton, t)!,
      okFill: Color.lerp(okFill, other.okFill, t)!,
      powerFill: Color.lerp(powerFill, other.powerFill, t)!,
      ringFill: Color.lerp(ringFill, other.ringFill, t)!,
      ringLabel: Color.lerp(ringLabel, other.ringLabel, t)!,
      keyRed: Color.lerp(keyRed, other.keyRed, t)!,
      keyGreen: Color.lerp(keyGreen, other.keyGreen, t)!,
      keyYellow: Color.lerp(keyYellow, other.keyYellow, t)!,
      keyBlue: Color.lerp(keyBlue, other.keyBlue, t)!,
      gridDot: Color.lerp(gridDot, other.gridDot, t)!,
      dropOutline: Color.lerp(dropOutline, other.dropOutline, t)!,
      dropOutlineInvalid: Color.lerp(
        dropOutlineInvalid,
        other.dropOutlineInvalid,
        t,
      )!,
    );
  }
}
