import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

final Uri _consoleUri = Uri.parse('https://console.anthropic.com');

/// "Get a key at console.anthropic.com", opened in the browser.
class ApiKeyConsoleLink extends StatelessWidget {
  const ApiKeyConsoleLink({super.key});

  static Future<void> _open() async {
    try {
      final opened = await launchUrl(
        _consoleUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && kDebugMode) debugPrint('ApiKeyConsoleLink: no browser');
    } on Exception catch (e) {
      if (kDebugMode) debugPrint('ApiKeyConsoleLink: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: _open,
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
