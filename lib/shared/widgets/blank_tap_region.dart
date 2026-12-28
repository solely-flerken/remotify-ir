import 'package:material_ui/material_ui.dart';

/// Calls [onBlankTap] for a tap inside [child] that no other widget claims,
/// like tapping empty space to leave delete mode. Taps that turn into a
/// scroll or pan don't count, and widgets with their own tap handler keep
/// their taps. Wrap items that have none but shouldn't end the mode in
/// [BlankTapExclude].
class BlankTapRegion extends StatelessWidget {
  const BlankTapRegion({
    super.key,
    required this.enabled,
    required this.onBlankTap,
    required this.child,
  });

  final bool enabled;
  final VoidCallback onBlankTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: enabled ? onBlankTap : null,
    child: child,
  );
}

/// Claims taps on [child] so an enclosing [BlankTapRegion] ignores them.
class BlankTapExclude extends StatelessWidget {
  const BlankTapExclude({super.key, required this.child});

  final Widget child;

  static void _claim() {}

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: _claim,
    child: child,
  );
}
