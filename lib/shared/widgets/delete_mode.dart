import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/blank_tap_region.dart';

/// Delete mode around a screen: while [active], back and a tap on
/// blank space call [onExit] instead of leaving the screen. Wrap the
/// jiggling items in [BlankTapExclude] so tapping them keeps the mode.
class DeleteModeScope extends StatelessWidget {
  const DeleteModeScope({
    super.key,
    required this.active,
    required this.onExit,
    required this.child,
  });

  final bool active;
  final VoidCallback onExit;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !active,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onExit();
    },
    child: BlankTapRegion(enabled: active, onBlankTap: onExit, child: child),
  );
}

/// The header action that ends delete mode.
class DeleteModeDoneButton extends StatelessWidget {
  const DeleteModeDoneButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.error,
        textStyle: theme.textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      onPressed: onPressed,
      child: Text(context.l10n.commonDone),
    );
  }
}
