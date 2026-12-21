import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/l10n/l10n.dart';

class BlankRemoteLink extends StatelessWidget {
  const BlankRemoteLink({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.all(12),
        foregroundColor: theme.colorScheme.onSurfaceVariant,
        textStyle: theme.textTheme.bodySmall!.copyWith(
          decoration: TextDecoration.underline,
          height: 1.5,
        ),
      ),
      onPressed: () => context.pushReplacementNamed('newRemoteEditor'),
      child: Text(context.l10n.editorBlankRemote),
    );
  }
}
