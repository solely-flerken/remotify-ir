import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_theme.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';
import 'package:remotify_ir/features/settings/settings_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: ref.watch(settingsProvider.select((s) => s.locale)),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(settingsProvider.select((s) => s.themeMode)),
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        final icons = dark ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            statusBarIconBrightness: icons,
            systemNavigationBarIconBrightness: icons,
          ),
          child: child!,
        );
      },
      routerConfig: ref.watch(routerProvider),
    );
  }
}
