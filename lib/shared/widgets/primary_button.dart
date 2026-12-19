import 'package:material_ui/material_ui.dart';

/// Solid high-contrast button. Null [onPressed] disables it.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
    this.icon,
  }) : _compact = false;

  /// Header-sized variant.
  const PrimaryButton.compact({
    super.key,
    required this.label,
    required this.onPressed,
  }) : height = 52,
       icon = null,
       _compact = true;

  final String label;
  final VoidCallback? onPressed;
  final double height;

  /// Optional leading icon.
  final IconData? icon;
  final bool _compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = theme.textTheme;
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: cs.onSurface,
        foregroundColor: cs.surface,
        disabledBackgroundColor: cs.onSurface.withValues(alpha: .3),
        disabledForegroundColor: cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        elevation: 0,
        splashFactory: NoSplash.splashFactory,
        padding: _compact
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 9)
            : null,
        minimumSize: _compact ? Size.zero : Size.fromHeight(height),
        tapTargetSize: _compact ? MaterialTapTargetSize.shrinkWrap : null,
        textStyle: _compact
            ? text.labelMedium!.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.2,
              )
            : text.titleSmall,
      ),
      onPressed: onPressed,
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Text(label),
              ],
            ),
    );
  }
}
