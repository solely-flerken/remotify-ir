import 'dart:ui' show PointMode;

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
    const half = GridMath.cellGap / 2;
    final points = <Offset>[
      for (var i = 0; i <= columns; i++)
        for (var j = 0; j <= rows; j++)
          Offset(i * GridMath.cellPitch - half, j * GridMath.cellPitch - half),
    ];
    canvas.drawPoints(
      PointMode.points,
      points,
      Paint()
        ..color = color
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(DotGridPainter old) =>
      old.columns != columns || old.rows != rows || old.color != color;
}
