import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_palette.dart';
import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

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
    required this.currentFill,
    required this.onCurrent,
    required this.captureHaloGap,
    required this.waitingFill,
    required this.onWaiting,
    required this.waitingOutline,
    required this.skippedOutlineOnRing,
    required this.conflictOutline,
    required this.illustrationBackground,
    required this.pressOverlay,
    required this.sendLight,
    required this.sendLightIdle,
    required this.buttonColorFills,
    required this.onButtonColors,
  });

  factory RemoteColors.from(ColorScheme cs) => cs.brightness == Brightness.dark
      ? RemoteColors.dark(cs)
      : RemoteColors.light(cs);

  factory RemoteColors.light(ColorScheme cs) => RemoteColors(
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
    currentFill: cs.tertiary,
    onCurrent: cs.onTertiary,
    captureHaloGap: cs.surface,
    waitingFill: cs.surface,
    onWaiting: AppPalette.charcoal,
    waitingOutline: AppPalette.charcoal,
    skippedOutlineOnRing: AppPalette.white,
    conflictOutline: cs.error,
    illustrationBackground: AppPalette.charcoal,
    pressOverlay: AppPalette.white.withValues(alpha: 0.22),
    sendLight: AppPalette.irLed,
    sendLightIdle: cs.outlineVariant,
    buttonColorFills: const {
      ButtonColor.red: AppPalette.red,
      ButtonColor.orange: AppPalette.buttonOrange,
      ButtonColor.yellow: AppPalette.keyYellow,
      ButtonColor.green: AppPalette.keyGreen,
      ButtonColor.blue: AppPalette.keyBlue,
      ButtonColor.purple: AppPalette.buttonPurple,
      ButtonColor.white: AppPalette.white,
    },
    onButtonColors: {
      ButtonColor.red: cs.onPrimary,
      ButtonColor.orange: AppPalette.charcoal,
      ButtonColor.yellow: AppPalette.charcoal,
      ButtonColor.green: cs.onPrimary,
      ButtonColor.blue: cs.onPrimary,
      ButtonColor.purple: cs.onPrimary,
      ButtonColor.white: AppPalette.charcoal,
    },
  );

  /// A graphite remote on a near-black surface.
  factory RemoteColors.dark(ColorScheme cs) => RemoteColors(
    buttonFill: AppPalette.darkButton,
    onButton: AppPalette.paper,
    okFill: AppPalette.darkOk,
    powerFill: cs.tertiary,
    ringFill: AppPalette.darkRing,
    ringLabel: cs.onSurfaceVariant,
    keyRed: AppPalette.red,
    keyGreen: AppPalette.keyGreen,
    keyYellow: AppPalette.keyYellow,
    keyBlue: AppPalette.keyBlue,
    gridDot: cs.onSurface.withValues(alpha: 0.22),
    dropOutline: cs.primary,
    dropOutlineInvalid: cs.error,
    currentFill: cs.tertiary,
    onCurrent: cs.onTertiary,
    captureHaloGap: cs.surface,
    waitingFill: cs.surface,
    onWaiting: cs.onSurface,
    waitingOutline: cs.onSurface,
    skippedOutlineOnRing: AppPalette.white,
    conflictOutline: cs.error,
    illustrationBackground: AppPalette.darkRing,
    pressOverlay: AppPalette.white.withValues(alpha: 0.12),
    sendLight: AppPalette.irLed,
    sendLightIdle: cs.outlineVariant,
    buttonColorFills: const {
      ButtonColor.red: AppPalette.red,
      ButtonColor.orange: AppPalette.buttonOrange,
      ButtonColor.yellow: AppPalette.keyYellow,
      ButtonColor.green: AppPalette.keyGreen,
      ButtonColor.blue: AppPalette.keyBlue,
      ButtonColor.purple: AppPalette.buttonPurple,
      ButtonColor.white: AppPalette.white,
    },
    onButtonColors: const {
      ButtonColor.red: AppPalette.white,
      ButtonColor.orange: AppPalette.charcoal,
      ButtonColor.yellow: AppPalette.charcoal,
      ButtonColor.green: AppPalette.white,
      ButtonColor.blue: AppPalette.white,
      ButtonColor.purple: AppPalette.white,
      ButtonColor.white: AppPalette.charcoal,
    },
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
  final Color currentFill;
  final Color onCurrent;
  final Color captureHaloGap;
  final Color waitingFill;
  final Color onWaiting;
  final Color waitingOutline;
  final Color skippedOutlineOnRing;
  final Color conflictOutline;
  final Color illustrationBackground;
  final Color pressOverlay;
  final Color sendLight;
  final Color sendLightIdle;

  /// Fill and glyph colour per [ButtonColor].
  final Map<ButtonColor, Color> buttonColorFills;
  final Map<ButtonColor, Color> onButtonColors;

  Color buttonColorFill(ButtonColor c) => buttonColorFills[c]!;
  Color onButtonColor(ButtonColor c) => onButtonColors[c]!;

  /// Fill and glyph colour of a solid button; [tint] wins over [label].
  (Color, Color) buttonColors(Label label, ButtonColor? tint) {
    if (tint != null) return (buttonColorFill(tint), onButtonColor(tint));
    final fill = switch (label) {
      Label.power => powerFill,
      Label.ok => okFill,
      _ => buttonFill,
    };
    return (fill, onButton);
  }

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
    Color? currentFill,
    Color? onCurrent,
    Color? captureHaloGap,
    Color? waitingFill,
    Color? onWaiting,
    Color? waitingOutline,
    Color? skippedOutlineOnRing,
    Color? conflictOutline,
    Color? illustrationBackground,
    Color? pressOverlay,
    Color? sendLight,
    Color? sendLightIdle,
    Map<ButtonColor, Color>? buttonColorFills,
    Map<ButtonColor, Color>? onButtonColors,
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
    currentFill: currentFill ?? this.currentFill,
    onCurrent: onCurrent ?? this.onCurrent,
    captureHaloGap: captureHaloGap ?? this.captureHaloGap,
    waitingFill: waitingFill ?? this.waitingFill,
    onWaiting: onWaiting ?? this.onWaiting,
    waitingOutline: waitingOutline ?? this.waitingOutline,
    skippedOutlineOnRing: skippedOutlineOnRing ?? this.skippedOutlineOnRing,
    conflictOutline: conflictOutline ?? this.conflictOutline,
    illustrationBackground:
        illustrationBackground ?? this.illustrationBackground,
    pressOverlay: pressOverlay ?? this.pressOverlay,
    sendLight: sendLight ?? this.sendLight,
    sendLightIdle: sendLightIdle ?? this.sendLightIdle,
    buttonColorFills: buttonColorFills ?? this.buttonColorFills,
    onButtonColors: onButtonColors ?? this.onButtonColors,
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
      currentFill: Color.lerp(currentFill, other.currentFill, t)!,
      onCurrent: Color.lerp(onCurrent, other.onCurrent, t)!,
      captureHaloGap: Color.lerp(captureHaloGap, other.captureHaloGap, t)!,
      waitingFill: Color.lerp(waitingFill, other.waitingFill, t)!,
      onWaiting: Color.lerp(onWaiting, other.onWaiting, t)!,
      waitingOutline: Color.lerp(waitingOutline, other.waitingOutline, t)!,
      skippedOutlineOnRing: Color.lerp(
        skippedOutlineOnRing,
        other.skippedOutlineOnRing,
        t,
      )!,
      conflictOutline: Color.lerp(conflictOutline, other.conflictOutline, t)!,
      illustrationBackground: Color.lerp(
        illustrationBackground,
        other.illustrationBackground,
        t,
      )!,
      pressOverlay: Color.lerp(pressOverlay, other.pressOverlay, t)!,
      sendLight: Color.lerp(sendLight, other.sendLight, t)!,
      sendLightIdle: Color.lerp(sendLightIdle, other.sendLightIdle, t)!,
      buttonColorFills: _lerpMap(buttonColorFills, other.buttonColorFills, t),
      onButtonColors: _lerpMap(onButtonColors, other.onButtonColors, t),
    );
  }
}

Map<ButtonColor, Color> _lerpMap(
  Map<ButtonColor, Color> a,
  Map<ButtonColor, Color> b,
  double t,
) => {for (final c in ButtonColor.values) c: Color.lerp(a[c], b[c], t)!};
