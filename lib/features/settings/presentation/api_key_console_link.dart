import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/open_external_url.dart';
import 'package:remotify_ir/l10n/l10n.dart';

final Uri _consoleUri = Uri.parse('https://console.anthropic.com');

/// "Get a key at console.anthropic.com", opened in the browser.
class ApiKeyConsoleLink extends StatelessWidget {
  const ApiKeyConsoleLink({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: () => openExternalUrl(_consoleUri),
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurface,
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 44),
        textStyle: theme.textTheme.labelMedium,
        splashFactory: NoSplash.splashFactory,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(context.l10n.apiKeyGetKey)),
          const SizedBox(width: 6),
          const Icon(Icons.open_in_new, size: 14),
        ],
      ),
    );
  }
}
