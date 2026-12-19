import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

enum ButtonFace { solid, ghost }

typedef ButtonLayout = ({
  Rect rect,
  Rect hitRect,
  ShapeBorder shape,
  ButtonFace face,
});

const double _rockerBodyRadius = 26;

ShapeBorder _shapeBorder(ButtonShape shape) => switch (shape) {
  ButtonShape.circle => const OvalBorder(),
  ButtonShape.pill => const StadiumBorder(),
  ButtonShape.roundedRect => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
};

/// Lays out the buttons of [c] inside a box of size [s], in slot order.
List<ButtonLayout> layoutComponent(Component c, Size s) {
  final w = s.width;
  final h = s.height;
  ButtonLayout solid(Rect r, ShapeBorder shape, {Rect? hit}) =>
      (rect: r, hitRect: hit ?? r, shape: shape, face: ButtonFace.solid);
  ButtonLayout ghost(Rect r, ShapeBorder shape) =>
      (rect: r, hitRect: r, shape: shape, face: ButtonFace.ghost);

  switch (c.type) {
    case ComponentType.single:
    case ComponentType.power:
      return [solid(Offset.zero & s, _shapeBorder(c.shape))];
    case ComponentType.mediaRow:
    case ComponentType.transportRow:
    case ComponentType.navRow:
      final n = c.buttons.length;
      final bw = (w - (n - 1) * GridMath.cellGap) / n;
      return [
        for (var i = 0; i < n; i++)
          solid(
            Rect.fromLTWH(i * (bw + GridMath.cellGap), 0, bw, h),
            _shapeBorder(c.shape),
          ),
      ];
    case ComponentType.numberPad:
      final cw = (w - 16) / 3;
      final rh = (h - 18) / 4;
      return [
        for (var i = 0; i < c.buttons.length; i++)
          () {
            final col = i == 9 ? 1 : i % 3;
            final row = i == 9 ? 3 : i ~/ 3;
            return solid(
              Rect.fromLTWH(col * (cw + 8), row * (rh + 6), cw, rh),
              const StadiumBorder(),
            );
          }(),
      ];
    case ComponentType.dPad:
      final d = math.min(w, h);
      final r = d / 2;
      final cx = w / 2;
      final cy = h / 2;
      final k = d / 168;
      ShapeBorder arrow() =>
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12 * k));
      return [
        ghost(
          Rect.fromLTWH(cx - 24 * k, cy - r + 6 * k, 48 * k, 44 * k),
          arrow(),
        ),
        ghost(
          Rect.fromLTWH(cx - r + 6 * k, cy - 24 * k, 44 * k, 48 * k),
          arrow(),
        ),
        solid(
          Rect.fromLTWH(cx - 24 * k, cy - 24 * k, 48 * k, 48 * k),
          const CircleBorder(),
        ),
        ghost(
          Rect.fromLTWH(cx + r - 50 * k, cy - 24 * k, 44 * k, 48 * k),
          arrow(),
        ),
        ghost(
          Rect.fromLTWH(cx - 24 * k, cy + r - 50 * k, 48 * k, 44 * k),
          arrow(),
        ),
      ];
    case ComponentType.rocker:
      final bh = rockerButtonHeight(s);
      return [
        ghost(
          Rect.fromLTWH(4, 4, w - 8, bh),
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(22),
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
        ),
        ghost(
          Rect.fromLTWH(4, h - 4 - bh, w - 8, bh),
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
              bottomLeft: Radius.circular(22),
              bottomRight: Radius.circular(22),
            ),
          ),
        ),
      ];
    case ComponentType.colorRow:
      final bw = (w - 24) / 4;
      return [
        for (var i = 0; i < c.buttons.length; i++)
          solid(
            Rect.fromLTWH(i * (bw + 8), (h - 24) / 2, bw, 24),
            const StadiumBorder(),
            hit: Rect.fromLTWH(i * (bw + 8), 0, bw, h),
          ),
      ];
  }
}

/// The circle behind a d-pad's buttons.
Rect dPadRingRect(Size s) {
  final d = math.min(s.width, s.height);
  return Rect.fromCenter(
    center: Offset(s.width / 2, s.height / 2),
    width: d,
    height: d,
  );
}

/// Height of each rocker button.
double rockerButtonHeight(Size s) => math.min(60, (s.height - 8 - 12) / 2);

/// Rocker body corner radius.
double get rockerBodyRadius => _rockerBodyRadius;

/// Middle text of a rocker ("VOL" / "CH"), or null when none applies or it
/// does not fit.
String? rockerMiddleLabel(Component c, Size s) {
  if (c.type != ComponentType.rocker) return null;
  final bh = rockerButtonHeight(s);
  if (s.height - 8 - 2 * bh < 12) return null;
  final a = c.buttons[0].label;
  final b = c.buttons[1].label;
  if (a == Label.volUp && b == Label.volDown) return 'VOL';
  if (a == Label.chUp && b == Label.chDown) return 'CH';
  return null;
}
