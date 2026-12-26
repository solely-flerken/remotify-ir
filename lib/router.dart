import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/capture/presentation/capture_screen.dart';
import 'package:remotify_ir/features/debug/presentation/debug_screen.dart';
import 'package:remotify_ir/features/editor/presentation/editor_screen.dart';
import 'package:remotify_ir/features/generation/presentation/generating_screen.dart';
import 'package:remotify_ir/features/generation/presentation/new_remote_screen.dart';
import 'package:remotify_ir/features/irdb/presentation/device_picker_screen.dart';
import 'package:remotify_ir/features/irdb/presentation/ir_device_search.dart';
import 'package:remotify_ir/features/remotes/presentation/remotes_list_screen.dart';
import 'package:remotify_ir/features/remotes/presentation/remote_screen.dart';
import 'package:remotify_ir/features/settings/presentation/settings_screen.dart';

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
            path: 'settings',
            name: 'settings',
            pageBuilder: (context, state) =>
                MaterialPage(key: state.pageKey, child: const SettingsScreen()),
          ),
          GoRoute(
            path: 'remote/:id',
            name: 'remote',
            pageBuilder: (context, state) => MaterialPage(
              key: state.pageKey,
              // Drawn live while a screen above it closes: mapping from the
              // device picker changes it then, which a snapshot would hide
              // until the transition ends.
              allowSnapshotting: false,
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
              child: const GeneratingScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/device-picker',
        name: 'devicePicker',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: DevicePickerScreen(fit: state.extra as IrDeviceFit?),
        ),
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
