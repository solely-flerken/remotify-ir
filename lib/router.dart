import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/capture/presentation/capture_screen.dart';
import 'package:remotify_ir/features/debug/presentation/debug_screen.dart';
import 'package:remotify_ir/features/editor/presentation/blank_remote_link.dart';
import 'package:remotify_ir/features/editor/presentation/editor_screen.dart';
import 'package:remotify_ir/features/generation/presentation/new_remote_screen.dart';
import 'package:remotify_ir/features/remotes/presentation/remotes_list_screen.dart';
import 'package:remotify_ir/features/remotes/presentation/remote_screen.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) =>
            MaterialPage(key: state.pageKey, child: const RemotesListScreen()),
        routes: [
          GoRoute(
            path: 'remote/:id',
            name: 'remote',
            pageBuilder: (context, state) => MaterialPage(
              key: state.pageKey,
              child: RemoteScreen(remoteId: state.pathParameters['id']!),
            ),
            routes: [
              GoRoute(
                path: 'capture',
                name: 'capture',
                pageBuilder: (context, state) => MaterialPage(
                  key: state.pageKey,
                  child: CaptureScreen(remoteId: state.pathParameters['id']!),
                ),
              ),
              GoRoute(
                path: 'edit',
                name: 'editRemote',
                pageBuilder: (context, state) => MaterialPage(
                  key: state.pageKey,
                  child: EditorScreen(remoteId: state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/new',
        name: 'new',
        pageBuilder: (context, state) =>
            MaterialPage(key: state.pageKey, child: const NewRemoteScreen()),
        routes: [
          GoRoute(
            path: 'generating',
            name: 'generating',
            pageBuilder: (context, state) => MaterialPage(
              key: state.pageKey,
              child: const _ComingSoon(title: 'New remote'),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/edit',
        name: 'newRemoteEditor',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const EditorScreen(remoteId: null),
        ),
      ),
      if (kDebugMode)
        GoRoute(
          path: '/debug',
          name: 'debug',
          pageBuilder: (context, state) =>
              MaterialPage(key: state.pageKey, child: const DebugScreen()),
        ),
    ],
  ),
);

// Placeholder for the generating screen; replaced in commit 25.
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
            const Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 24, 32),
                child: Column(
                  children: [
                    Spacer(),
                    Center(child: BlankRemoteLink()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
