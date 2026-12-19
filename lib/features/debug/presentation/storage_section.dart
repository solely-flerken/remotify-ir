import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/debug/debug_providers.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';

class StorageSection extends ConsumerWidget {
  const StorageSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final remotes = ref.watch(remotesProvider);
    final repo = ref.read(remoteRepositoryProvider);

    Future<void> addSample() async {
      var power = Component.create(ComponentType.power, x: 0, y: 0);
      final dPad = Component.create(ComponentType.dPad, x: 1, y: 0);
      final last = ref.read(patternLogProvider).last;
      if (last != null) {
        power = power.copyWith(
          buttons: [power.buttons.first.copyWith(pattern: last)],
        );
      }
      await repo.create(components: [power, dPad]);
    }

    Future<void> deleteAll() async {
      final all = remotes.value ?? const [];
      for (final r in all) {
        await repo.delete(r.id);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Storage', style: text.labelLarge),
        const SizedBox(height: 8),
        remotes.when(
          data: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Remotes: ${list.length}', style: text.bodyMedium),
              for (final r in list) Text(r.name, style: text.bodySmall),
            ],
          ),
          loading: () => Text('Loading…', style: text.bodySmall),
          error: (e, _) => Text(
            e.toString(),
            style: text.bodyMedium?.copyWith(color: theme.colorScheme.error),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(onPressed: addSample, child: const Text('Add sample')),
            OutlinedButton(
              onPressed: deleteAll,
              child: const Text('Delete all'),
            ),
          ],
        ),
      ],
    );
  }
}
