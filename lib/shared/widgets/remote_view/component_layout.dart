import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

enum ButtonFace { solid, ghost }

/// Whether the button in [slot] of a [type] component is drawn as a ghost on
/// its ring (d-pad arrows, rocker halves), which ignores its colour.
bool isGhostButton(ComponentType type, String slot) => switch (type) {
  ComponentType.dPad => slot != 'ok',
  ComponentType.rocker => true,
  _ => false,
};

/// [rect] is where the button is drawn and [hitRect] where it takes taps.
/// When [hitPath] is set (relative to [hitRect]), only taps inside it count,
/// so hit areas of neighbouring buttons may overlap as rectangles.
typedef ButtonLayout = ({
  Rect rect,
  Rect hitRect,
  Path? hitPath,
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
  // [i] is the button's index in [c].
  ButtonLayout button(
    int i,
    Rect r,
    ShapeBorder shape, {
    Rect? hit,
    Path? path,
  }) => (
    rect: r,
    hitRect: hit ?? r,
    hitPath: path,
    shape: shape,
    face: isGhostButton(c.type, c.buttons[i].slot)
        ? ButtonFace.ghost
        : ButtonFace.solid,
  );

  switch (c.type) {
    case ComponentType.single:
    case ComponentType.power:
      return [button(0, Offset.zero & s, _shapeBorder(c.shape))];
    case ComponentType.mediaRow:
    case ComponentType.transportRow:
    case ComponentType.navRow:
      final n = c.buttons.length;
      final bw = (w - (n - 1) * GridMath.cellGap) / n;
      return [
        for (var i = 0; i < n; i++)
          button(
            i,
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
            return button(
              i,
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
      // OK takes taps a little past its edge (arrows start 34k out); each
      // arrow takes the rest of its quarter of the component, split along
      // the diagonals.
      final okHit = Rect.fromCircle(center: Offset(cx, cy), radius: 30 * k);
      final far = math.max(w, h);
      ButtonLayout arrowButton(int i, Rect r, Offset a, Offset b) {
        final wedge = Path()
          ..moveTo(cx, cy)
          ..lineTo(cx + a.dx * far, cy + a.dy * far)
          ..lineTo(cx + b.dx * far, cy + b.dy * far)
          ..close();
        final area = Path.combine(
          PathOperation.difference,
          Path.combine(
            PathOperation.intersect,
            wedge,
            Path()..addRect(Offset.zero & s),
          ),
          Path()..addOval(okHit),
        );
        final hit = area.getBounds();
        return button(i, r, arrow(), hit: hit, path: area.shift(-hit.topLeft));
      }

      return [
        arrowButton(
          0,
          Rect.fromLTWH(cx - 24 * k, cy - r + 6 * k, 48 * k, 44 * k),
          const Offset(-1, -1),
          const Offset(1, -1),
        ),
        arrowButton(
          1,
          Rect.fromLTWH(cx - r + 6 * k, cy - 24 * k, 44 * k, 48 * k),
          const Offset(-1, -1),
          const Offset(-1, 1),
        ),
        button(
          2,
          Rect.fromLTWH(cx - 24 * k, cy - 24 * k, 48 * k, 48 * k),
          const CircleBorder(),
          hit: okHit,
          path: Path()..addOval(Offset.zero & okHit.size),
        ),
        arrowButton(
          3,
          Rect.fromLTWH(cx + r - 50 * k, cy - 24 * k, 44 * k, 48 * k),
          const Offset(1, -1),
          const Offset(1, 1),
        ),
        arrowButton(
          4,
          Rect.fromLTWH(cx - 24 * k, cy + r - 50 * k, 48 * k, 44 * k),
          const Offset(-1, 1),
          const Offset(1, 1),
        ),
      ];
    case ComponentType.rocker:
      final bh = rockerButtonHeight(s);
      return [
        button(
          0,
          Rect.fromLTWH(4, 4, w - 8, bh),
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(22),
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          // Each half of the body takes taps for its button.
          hit: Rect.fromLTWH(0, 0, w, h / 2),
        ),
        button(
          1,
          Rect.fromLTWH(4, h - 4 - bh, w - 8, bh),
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
              bottomLeft: Radius.circular(22),
              bottomRight: Radius.circular(22),
            ),
          ),
          hit: Rect.fromLTWH(0, h / 2, w, h - h / 2),
        ),
      ];
    case ComponentType.colorRow:
      const gap = 8.0;
      final bw = (w - 3 * gap) / 4;
      return [
        for (var i = 0; i < c.buttons.length; i++)
          button(
            i,
            Rect.fromLTWH(i * (bw + gap), (h - 24) / 2, bw, 24),
            const StadiumBorder(),
            // Full height, and the gaps split between neighbours.
            hit: Rect.fromLTWH(
              i * (bw + gap) - gap / 2,
              0,
              bw + gap,
              h,
            ).intersect(Offset.zero & s),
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
