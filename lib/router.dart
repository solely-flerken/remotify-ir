import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/capture/presentation/capture_screen.dart';
import 'package:remotify_ir/features/debug/presentation/debug_screen.dart';
import 'package:remotify_ir/features/editor/presentation/editor_screen.dart';
import 'package:remotify_ir/features/generation/presentation/generating_screen.dart';
import 'package:remotify_ir/features/generation/presentation/new_from_database_screen.dart';
import 'package:remotify_ir/features/generation/presentation/new_remote_screen.dart';
import 'package:remotify_ir/features/irdb/presentation/device_picker_screen.dart';
import 'package:remotify_ir/features/irdb/presentation/ir_device_search.dart';
import 'package:remotify_ir/features/remotes/presentation/remotes_list_screen.dart';
import 'package:remotify_ir/features/remotes/presentation/remote_screen.dart';
import 'package:remotify_ir/features/settings/presentation/settings_screen.dart';

/// Every screen's page. Drawn live, never as a snapshot, while a screen
/// above it opens or closes: a screen can change while it is covered (a
/// notice runs out, a mapping lands), and a snapshot would show it as it was
/// until the transition ends, then jump.
Page<void> _page(GoRouterState state, Widget child) =>
    MaterialPage(key: state.pageKey, allowSnapshotting: false, child: child);

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) =>
            _page(state, const RemotesListScreen()),
        routes: [
          // Under the remotes list, so going here from deeper in the new
          // remote flow leaves only the list below the editor.
          GoRoute(
            path: 'edit',
            name: 'newRemoteEditor',
            pageBuilder: (context, state) =>
                _page(state, const EditorScreen(remoteId: null)),
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            pageBuilder: (context, state) =>
                _page(state, const SettingsScreen()),
          ),
          GoRoute(
            path: 'remote/:id',
            name: 'remote',
            pageBuilder: (context, state) => _page(
              state,
              RemoteScreen(remoteId: state.pathParameters['id']!),
            ),
            routes: [
              GoRoute(
                path: 'capture',
                name: 'capture',
                pageBuilder: (context, state) => _page(
                  state,
                  CaptureScreen(remoteId: state.pathParameters['id']!),
                ),
              ),
              GoRoute(
                path: 'edit',
                name: 'editRemote',
                pageBuilder: (context, state) => _page(
                  state,
                  EditorScreen(remoteId: state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/new',
        name: 'new',
        pageBuilder: (context, state) => _page(state, const NewRemoteScreen()),
        routes: [
          GoRoute(
            path: 'generating',
            name: 'generating',
            pageBuilder: (context, state) =>
                _page(state, const GeneratingScreen()),
          ),
          GoRoute(
            path: 'database',
            name: 'newFromDatabase',
            pageBuilder: (context, state) =>
                _page(state, const NewFromDatabaseScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '/device-picker',
        name: 'devicePicker',
        pageBuilder: (context, state) =>
            _page(state, DevicePickerScreen(fit: state.extra as IrDeviceFit?)),
      ),
      if (kDebugMode)
        GoRoute(
          path: '/debug',
          name: 'debug',
          pageBuilder: (context, state) => _page(state, const DebugScreen()),
        ),
    ],
  ),
);
