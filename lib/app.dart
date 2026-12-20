import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_theme.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';
import 'package:remotify_ir/features/settings/settings_providers.dart';
import 'package:remotify_ir/router.dart';

class RemotifyApp extends ConsumerWidget {
  const RemotifyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Create the Receiver at launch so an attached one is connected before
    // the first Save checks for it.
    ref.watch(receiverProvider);
    return MaterialApp.router(
      title: 'Remotify IR',
      theme: AppTheme.light(),
      // A real dark theme follows; reuse the light one until it exists.
      darkTheme: AppTheme.light(),
      themeMode: ref.watch(settingsProvider.select((s) => s.themeMode)),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
