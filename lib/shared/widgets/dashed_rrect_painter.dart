import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

/// Paints a dashed rounded-rectangle outline filling the canvas.
class DashedRRectPainter extends CustomPainter {
  DashedRRectPainter({
    required this.color,
    required this.radius,
    this.strokeWidth = 1.5,
    this.dash = 4.5,
    this.gap = 4.5,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(strokeWidth / 2),
      Radius.circular(radius - strokeWidth / 2),
    );
    _paintDashed(
      canvas,
      Path()..addRRect(rrect),
      color,
      strokeWidth,
      dash,
      gap,
    );
  }

  @override
  bool shouldRepaint(DashedRRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap;
}

/// Paints a dashed outline of an arbitrary [ShapeBorder] filling the canvas.
class DashedShapePainter extends CustomPainter {
  DashedShapePainter({
    required this.shape,
    required this.color,
    this.strokeWidth = 1.5,
    this.dash = 4.5,
    this.gap = 4.5,
  });

  final ShapeBorder shape;
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.getOuterPath(
      (Offset.zero & size).deflate(strokeWidth / 2),
    );
    _paintDashed(canvas, path, color, strokeWidth, dash, gap);
  }

  @override
  bool shouldRepaint(DashedShapePainter old) =>
      old.shape != shape ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap;
}

void _paintDashed(
  Canvas canvas,
  Path path,
  Color color,
  double strokeWidth,
  double dash,
  double gap,
) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth;
  for (final PathMetric m in path.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      canvas.drawPath(m.extractPath(d, d + dash), paint);
      d += dash + gap;
    }
  }
}
