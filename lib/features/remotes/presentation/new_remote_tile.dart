import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/dashed_tile.dart';

class NewRemoteTile extends StatelessWidget {
  const NewRemoteTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return DashedTile(
      onTap: onTap,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: cs.onSurface,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 48,
                child: Icon(Icons.add, size: 20, color: cs.surface),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.l10n.commonNewRemote,
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}
