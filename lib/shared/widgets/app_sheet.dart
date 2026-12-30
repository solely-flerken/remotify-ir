import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/shared/widgets/primary_button.dart';

/// Opens a modal bottom sheet, usually an [AppSheet], at most 85% of the
/// screen high.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.85,
    ),
    builder: builder,
  );
}

/// A bottom sheet with a [title], scrolling [child] and a pinned primary
/// action; it moves up with the keyboard.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.child,
  });

  final String title;
  final String actionLabel;

  /// Null disables the action.
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Flexible(child: SingleChildScrollView(child: child)),
          const SizedBox(height: 16),
          PrimaryButton(label: actionLabel, onPressed: onAction),
        ],
      ),
    );
  }
}
