import 'package:material_ui/material_ui.dart';

/// Swaps [child] for a new one, told apart by its key, without jumps in the
/// layout around it.
///
/// The space it takes grows or shrinks smoothly. An incoming child fades in
/// from [fadeInFrom] on; an outgoing one fades out before its space closes.
/// Without animations (the user asked for reduced motion) the swap is
/// instant. So is a swap made while the screen is covered by another one:
/// it's already done when the screen shows again, as if it had played out
/// meanwhile, instead of moving the layout then.
///
/// [StatusNotice] uses it, so a notice that runs out on a covered screen has
/// closed its space by the time the screen shows again.
class SmoothSwap extends StatefulWidget {
  const SmoothSwap({
    super.key,
    this.child,
    this.alignment = Alignment.topCenter,
    this.enterOffset = Offset.zero,
    this.fadeInFrom = 0.4,
  });

  /// How long the space takes to open or close.
  static const Duration _sizeDuration = Duration(milliseconds: 320);

  /// How long an outgoing child takes to fade out.
  static const Duration _fadeOutDuration = Duration(milliseconds: 160);

  /// What shows; null takes no space.
  final Widget? child;

  /// Where the children sit while the space changes: the edge that stays.
  final AlignmentGeometry alignment;

  /// Where an incoming child starts, as a fraction of its size.
  final Offset enterOffset;

  /// How far the space has opened, from 0 to 1, when an incoming child starts
  /// to fade in. The default waits until it has mostly opened, so the child
  /// never shows clipped; 0 shows it at once.
  final double fadeInFrom;

  @override
  State<SmoothSwap> createState() => _SmoothSwapState();
}

class _SmoothSwapState extends State<SmoothSwap> {
  /// Counts swaps made while the screen is covered. A covered screen is
  /// neither laid out nor animated, so such a swap would only start to
  /// animate once the screen is laid out again, in front of the user.
  /// Instead it starts the swap over: a fresh one takes its child's size on
  /// its first layout, with nothing to animate.
  int _coveredSwaps = 0;

  @override
  void didUpdateWidget(SmoothSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final covered = !TickerMode.getValuesNotifier(context).value.enabled;
    if (covered && !_sameChild(oldWidget.child, widget.child)) {
      _coveredSwaps++;
    }
  }

  /// Whether [b] is shown in place of [a] without a swap, the test
  /// [AnimatedSwitcher] makes.
  static bool _sameChild(Widget? a, Widget? b) =>
      a == null ? b == null : b != null && Widget.canUpdate(a, b);

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final alignment = widget.alignment;
    final enterOffset = widget.enterOffset;
    return AnimatedSize(
      key: ValueKey(_coveredSwaps),
      duration: still ? Duration.zero : SmoothSwap._sizeDuration,
      curve: Curves.easeInOutCubic,
      alignment: alignment,
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : SmoothSwap._sizeDuration,
        reverseDuration: still ? Duration.zero : SmoothSwap._fadeOutDuration,
        switchInCurve: Interval(widget.fadeInFrom, 1, curve: Curves.easeOut),
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: enterOffset == Offset.zero
              ? child
              : SlideTransition(
                  position: Tween(
                    begin: enterOffset,
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
        ),
        layoutBuilder: (current, previous) =>
            Stack(alignment: alignment, children: [...previous, ?current]),
        // Full width even when empty, so only the height animates.
        child: widget.child ?? const SizedBox(width: double.infinity),
      ),
    );
  }
}
