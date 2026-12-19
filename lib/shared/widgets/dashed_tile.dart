import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/shared/widgets/dashed_rrect_painter.dart';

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
      foregroundPainter: DashedRRectPainter(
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
