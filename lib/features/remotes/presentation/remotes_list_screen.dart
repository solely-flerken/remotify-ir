import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/remotes/presentation/new_remote_tile.dart';
import 'package:remotify_ir/features/remotes/presentation/remote_tile.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';

class RemotesListScreen extends ConsumerWidget {
  const RemotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Remotes',
              actions: [
                if (kDebugMode)
                  IconButton(
                    icon: const Icon(Icons.bug_report_outlined),
                    tooltip: 'Debug',
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    onPressed: () => context.pushNamed('debug'),
                  ),
              ],
            ),
            Expanded(
              child: ref
                  .watch(remotesProvider)
                  .when(
                    data: (list) => GridView.builder(
                      padding: const EdgeInsets.all(24),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            mainAxisExtent: 220,
                          ),
                      itemCount: list.length + 1,
                      itemBuilder: (context, i) {
                        if (i == list.length) {
                          return NewRemoteTile(
                            onTap: () => context.pushNamed('new'),
                          );
                        }
                        final r = list[i];
                        return RemoteTile(
                          key: ValueKey(r.id),
                          remote: r,
                          onTap: () => context.pushNamed(
                            'remote',
                            pathParameters: {'id': r.id},
                          ),
                        );
                      },
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Couldn't load remotes",
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          TextButton(
                            onPressed: () => ref.invalidate(remotesProvider),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
