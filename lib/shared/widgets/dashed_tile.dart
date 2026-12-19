import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

class DashedTile extends StatelessWidget {
  const DashedTile({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 12,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final borderRadius = BorderRadius.circular(radius);
    return CustomPaint(
      foregroundPainter: _DashedRRectPainter(
        color: cs.onSurface,
        radius: radius,
      ),
      child: Material(
        color: cs.surface,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(borderRadius: borderRadius),
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.color, required this.radius});

  static const double strokeWidth = 1.5;
  static const double dash = 4.5;
  static const double gap = 4.5;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(strokeWidth / 2),
      Radius.circular(radius - strokeWidth / 2),
    );
    final path = Path()..addRRect(rrect);
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color || old.radius != radius;
}
