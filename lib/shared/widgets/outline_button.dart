import 'package:material_ui/material_ui.dart';

/// Outlined high-contrast button. Null [onPressed] disables it.
class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: cs.onSurface,
        backgroundColor: cs.surface,
        disabledForegroundColor: cs.onSurface.withValues(alpha: .3),
        side: BorderSide(color: cs.onSurface, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        minimumSize: Size.fromHeight(height),
        textStyle: theme.textTheme.titleSmall,
        splashFactory: NoSplash.splashFactory,
        elevation: 0,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
