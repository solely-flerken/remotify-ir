import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';

/// Paints the editing grid's intersection dots (design units).
class DotGridPainter extends CustomPainter {
  const DotGridPainter({
    required this.columns,
    required this.rows,
    required this.color,
  });

  final int columns;
  final int rows;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const half = GridMath.cellGap / 2;
    for (var i = 0; i <= columns; i++) {
      for (var j = 0; j <= rows; j++) {
        canvas.drawCircle(
          Offset(i * GridMath.cellPitch - half, j * GridMath.cellPitch - half),
          2,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DotGridPainter old) =>
      old.columns != columns || old.rows != rows || old.color != color;
}
