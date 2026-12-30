import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/generation/domain/free_quota.dart';
import 'package:remotify_ir/features/settings/presentation/usage_card.dart';
import 'package:remotify_ir/l10n/l10n.dart';

class FreeQuotaCard extends StatelessWidget {
  const FreeQuotaCard({super.key, required this.quota});

  final FreeQuota quota;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return UsageCard(
      label: quota.isExhausted ? l10n.freeQuotaUsedUp : l10n.freeQuotaInUse,
      children: [
        Text(
          l10n.freeQuotaLeft(quota.left, quota.limit),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        _QuotaBar(left: quota.left, limit: quota.limit),
        const SizedBox(height: 10),
        Text(
          l10n.freeQuotaResets(quota.resetsAt.toLocal()),
          style: theme.textTheme.bodySmall!.copyWith(height: 1.5),
        ),
      ],
    );
  }
}

/// One segment per generation; the filled ones are left.
class _QuotaBar extends StatelessWidget {
  const _QuotaBar({required this.left, required this.limit});

  final int left;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return ExcludeSemantics(
      child: Row(
        spacing: 3,
        children: [
          for (var i = 0; i < limit; i++)
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: i < left ? color : color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
