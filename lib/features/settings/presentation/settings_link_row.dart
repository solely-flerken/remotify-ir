import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/utils/open_external_url.dart';

/// A setting's name that opens [uri] in the browser when tapped.
class SettingsLinkRow extends StatelessWidget {
  const SettingsLinkRow({
    super.key,
    required this.label,
    required this.uri,
    this.height = 44,
  });

  final String label;
  final Uri uri;

  /// The row's height, which is also its tap target.
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => openExternalUrl(uri),
      splashFactory: NoSplash.splashFactory,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
            const SizedBox(width: 12),
            Icon(
              Icons.open_in_new,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
