import 'dart:ui' show Rect;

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

  static double scaleToFit(double width, int columns) =>
      width / spanToPx(columns);
}
