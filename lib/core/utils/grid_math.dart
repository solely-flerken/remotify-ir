import 'dart:ui' show Rect;

/// Cell-space bounds of a grid; [right] and [bottom] are exclusive.
typedef CellBounds = ({int left, int top, int right, int bottom});

/// A rectangle in whole grid cells.
typedef CellBox = ({int x, int y, int w, int h});

/// Design-unit geometry of the remote canvas grid.
abstract final class GridMath {
  static const double cellSize = 52;
  static const double cellGap = 6;
  static const double cellPitch = 58;

  static double cellToPx(int c) => c * cellPitch;

  static double spanToPx(int cells) => cells * cellPitch - cellGap;

  static Rect cellRect(int x, int y, int w, int h) =>
      Rect.fromLTWH(cellToPx(x), cellToPx(y), spanToPx(w), spanToPx(h));

  static int pxToCell(double px) => (px / cellPitch).floor();

  /// Bounding box of [boxes] (right and bottom exclusive); null when empty.
  static CellBounds? extent(Iterable<CellBox> boxes) {
    if (boxes.isEmpty) return null;
    var left = boxes.first.x;
    var top = boxes.first.y;
    var right = left + boxes.first.w;
    var bottom = top + boxes.first.h;
    for (final b in boxes) {
      if (b.x < left) left = b.x;
      if (b.y < top) top = b.y;
      if (b.x + b.w > right) right = b.x + b.w;
      if (b.y + b.h > bottom) bottom = b.y + b.h;
    }
    return (left: left, top: top, right: right, bottom: bottom);
  }

  /// Top-left cell for a footprint of [span] cells centred at [centrePx]
  /// (grid px) along one axis.
  static int snapOrigin(double centrePx, int span) =>
      ((centrePx - spanToPx(span) / 2) / cellPitch).round();

  static bool overlaps(CellBox a, CellBox b) =>
      a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;

  static double scaleToFit(double width, int columns) =>
      width / spanToPx(columns);
}
