import 'package:material_ui/material_ui.dart';

/// A dot and a short status text. With [pulse] the dot fades 1 -> 0.3 -> 1
/// (unless the user asked for reduced motion). With [announce] the line is
/// a live region, for errors.
class StatusLine extends StatefulWidget {
  const StatusLine({
    required this.text,
    required this.color,
    this.textColor,
    this.pulse = false,
    this.announce = false,
    super.key,
  });

  final String text;
  final Color color;
  final Color? textColor;
  final bool pulse;
  final bool announce;

  @override
  State<StatusLine> createState() => _StatusLineState();
}

class _StatusLineState extends State<StatusLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.3), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 0.3, end: 1.0), weight: 1),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(StatusLine old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final shouldRun = widget.pulse && !MediaQuery.disableAnimationsOf(context);
    if (shouldRun && !_running) {
      _controller.repeat();
    } else if (!shouldRun && _running) {
      _controller.stop();
      _controller.value = 0;
    }
    _running = shouldRun;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
    );
    return Semantics(
      liveRegion: widget.announce,
      child: Row(
        children: [
          ExcludeSemantics(
            child: widget.pulse
                ? FadeTransition(opacity: _opacity, child: dot)
                : dot,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.text,
              style: theme.textTheme.titleMedium!.copyWith(
                fontSize: 16,
                color: widget.textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
