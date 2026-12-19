import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class Jiggle extends StatefulWidget {
  const Jiggle({
    super.key,
    required this.child,
    this.enabled = true,
    this.degrees = 1.2,
    this.halfPhase = false,
  });

  final Widget child;
  final bool enabled;
  final double degrees;
  final bool halfPhase;

  static const Duration period = Duration(milliseconds: 280);

  @override
  State<Jiggle> createState() => _JiggleState();
}

class _JiggleState extends State<Jiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Jiggle.period,
  );

  bool get _active =>
      widget.enabled && !MediaQuery.disableAnimationsOf(context);

  void _sync() {
    if (_active) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller
        ..stop()
        ..reset();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Jiggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        var rad = 0.0;
        if (active) {
          final u = (_controller.value + (widget.halfPhase ? .5 : 0)) % 1;
          final p = u < .5
              ? Curves.easeInOut.transform(u * 2)
              : 1 - Curves.easeInOut.transform((u - .5) * 2);
          rad = (2 * p - 1) * widget.degrees * math.pi / 180;
        }
        return Transform.rotate(angle: rad, child: child);
      },
    );
  }
}
