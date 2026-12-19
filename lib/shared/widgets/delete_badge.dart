import 'package:material_ui/material_ui.dart';

class DeleteBadge extends StatefulWidget {
  const DeleteBadge({
    super.key,
    required this.onPressed,
    required this.semanticLabel,
  });

  final VoidCallback onPressed;
  final String semanticLabel;

  static const double size = 32;

  @override
  State<DeleteBadge> createState() => _DeleteBadgeState();
}

class _DeleteBadgeState extends State<DeleteBadge> {
  bool _pressed = false;

  void _setPressed(bool v) => setState(() => _pressed = v);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? .9 : 1,
          duration: const Duration(milliseconds: 100),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: cs.error,
              shape: CircleBorder(
                side: BorderSide(color: cs.surface, width: 2),
              ),
            ),
            child: SizedBox.square(
              dimension: DeleteBadge.size,
              child: Center(
                child: CustomPaint(
                  size: const Size(14, 14),
                  painter: _CrossPainter(cs.onError),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CrossPainter extends CustomPainter {
  _CrossPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(3.5, 3.5), const Offset(10.5, 10.5), paint);
    canvas.drawLine(const Offset(10.5, 3.5), const Offset(3.5, 10.5), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}
