import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/remote_colors.dart';

/// A small light that blinks on every [listenable] tick (one per sent signal).
class SendIndicator extends StatefulWidget {
  const SendIndicator({super.key, required this.listenable});

  final Listenable listenable;

  @override
  State<SendIndicator> createState() => _SendIndicatorState();
}

class _SendIndicatorState extends State<SendIndicator>
    with SingleTickerProviderStateMixin {
  static const _lit = Duration(milliseconds: 90);
  static const _fade = Duration(milliseconds: 120);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _lit + _fade,
    value: 1,
  );

  /// 1 while lit, then eases down to 0.
  late final Animation<double> _glow = TweenSequence<double>([
    TweenSequenceItem(
      tween: ConstantTween(1),
      weight: _lit.inMilliseconds.toDouble(),
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: 1, end: 0),
      weight: _fade.inMilliseconds.toDouble(),
    ),
  ]).animate(_controller);

  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_onTick);
  }

  @override
  void didUpdateWidget(SendIndicator old) {
    super.didUpdateWidget(old);
    if (old.listenable != widget.listenable) {
      old.listenable.removeListener(_onTick);
      widget.listenable.addListener(_onTick);
    }
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_onTick);
    _controller.dispose();
    super.dispose();
  }

  void _onTick() => _controller.forward(from: 0);

  @override
  Widget build(BuildContext context) {
    final colors = RemoteColors.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: AnimatedBuilder(
            animation: _glow,
            builder: (context, _) {
              final t = _glow.value;
              return Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.lerp(colors.sendLightIdle, colors.sendLight, t),
                  boxShadow: [
                    BoxShadow(
                      color: colors.sendLight.withValues(alpha: 0.6 * t),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
