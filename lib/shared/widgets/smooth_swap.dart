import 'package:material_ui/material_ui.dart';

/// Swaps [child] for a new one, told apart by its key, without jumps in the
/// layout around it.
///
/// The space it takes grows or shrinks smoothly. An incoming child fades in
/// from [fadeInFrom] on; an outgoing one fades out before its space closes.
/// Without animations (the user asked for reduced motion) the swap is
/// instant.
class SmoothSwap extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedSize(
      duration: still ? Duration.zero : _sizeDuration,
      curve: Curves.easeInOutCubic,
      alignment: alignment,
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : _sizeDuration,
        reverseDuration: still ? Duration.zero : _fadeOutDuration,
        switchInCurve: Interval(fadeInFrom, 1, curve: Curves.easeOut),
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
        child: child ?? const SizedBox(width: double.infinity),
      ),
    );
  }
}
