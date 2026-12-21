import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/l10n/generated/app_localizations.dart';

export 'package:remotify_ir/l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Strings outside the widget tree: [chosen], or the language resolved the way [MaterialApp] does.
AppLocalizations appLocalizationsFor(Locale? chosen) => lookupAppLocalizations(
  chosen ??
      basicLocaleListResolution(
        PlatformDispatcher.instance.locales,
        AppLocalizations.supportedLocales,
      ),
);
