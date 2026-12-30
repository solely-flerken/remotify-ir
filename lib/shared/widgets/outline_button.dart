import 'package:material_ui/material_ui.dart';

/// Outlined high-contrast button. Null [onPressed] disables it.
class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
    this.icon,
    this.padding,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;

  /// Optional leading icon.
  final IconData? icon;

  /// Overrides the default inner padding, for buttons sharing a row.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: cs.onSurface,
        backgroundColor: cs.surface,
        disabledForegroundColor: cs.onSurface.withValues(alpha: .3),
        side: BorderSide(
          color: onPressed == null
              ? cs.onSurface.withValues(alpha: .3)
              : cs.onSurface,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        minimumSize: Size.fromHeight(height),
        padding: padding,
        textStyle: theme.textTheme.titleSmall,
        splashFactory: NoSplash.splashFactory,
        elevation: 0,
      ),
      onPressed: onPressed,
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    );
  }
}
