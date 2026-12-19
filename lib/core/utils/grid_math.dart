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

  /// Bounds of the editing grid (right and bottom exclusive). Horizontally it
  /// spans [columns] plus one cell on each side; vertically the boxes' extent
  /// plus one row above and below. With no boxes, [emptyRows] rows plus one
  /// on each side.
  ///
  /// Examples with columns 6: boxes spanning x 0..6, y 0..10 give
  /// (-1, -1, 7, 11); a single 1x1 box at (2, 3) gives (-1, 2, 7, 5); no boxes
  /// give (-1, -1, 7, 7).
  static CellBounds gridBounds(
    Iterable<CellBox> boxes, {
    required int columns,
    int emptyRows = 6,
  }) {
    // Horizontally the grid always spans the full remote width plus one
    // cell on each side, so it never shrinks while components are placed.
    var left = 0;
    var right = columns;
    if (boxes.isEmpty) {
      return (left: left - 1, top: -1, right: right + 1, bottom: emptyRows + 1);
    }
    var top = boxes.first.y;
    var bottom = boxes.first.y + boxes.first.h;
    for (final b in boxes) {
      if (b.x < left) left = b.x;
      if (b.y < top) top = b.y;
      if (b.x + b.w > right) right = b.x + b.w;
      if (b.y + b.h > bottom) bottom = b.y + b.h;
    }
    return (left: left - 1, top: top - 1, right: right + 1, bottom: bottom + 1);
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
