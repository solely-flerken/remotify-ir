import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/debug/presentation/debug_screen.dart';
import 'package:remotify_ir/features/remotes/presentation/remotes_list_screen.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/remote_view/remote_view.dart';

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) =>
            MaterialPage(key: state.pageKey, child: const RemotesListScreen()),
      ),
      GoRoute(
        path: '/new',
        name: 'new',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const _ComingSoon(title: 'New remote'),
        ),
      ),
      GoRoute(
        path: '/remote/:id',
        name: 'remote',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: _RemotePlaceholder(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/debug',
        name: 'debug',
        pageBuilder: (context, state) =>
            MaterialPage(key: state.pageKey, child: const DebugScreen()),
      ),
    ],
  ),
);

// Placeholder; replaced in commit 24.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: title,
              leading: IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Close',
                onPressed: context.pop,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder; replaced in commit 11.
class _RemotePlaceholder extends ConsumerWidget {
  const _RemotePlaceholder({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remote = ref.watch(remoteProvider(id)).value;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: remote?.name ?? '',
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Back',
                onPressed: context.pop,
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: remote == null
                      ? const Text('Remote not found')
                      : RemoteView(remote: remote),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
