import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/settings/settings_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';

/// Each language is named in its own language.
final _languages = [
  for (final locale in AppLocalizations.supportedLocales)
    (locale: locale, name: lookupAppLocalizations(locale).languageName),
]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DropdownMenu<Locale?>(
      expandedInsets: EdgeInsets.zero,
      leadingIcon: const Icon(Icons.language),
      initialSelection: ref.watch(settingsProvider.select((s) => s.locale)),
      requestFocusOnTap: false,
      menuHeight: 360,
      dropdownMenuEntries: [
        DropdownMenuEntry(
          value: null,
          label: context.l10n.settingsLanguageSystem,
        ),
        for (final (:locale, :name) in _languages)
          DropdownMenuEntry(value: locale, label: name),
      ],
      onSelected: ref.read(settingsProvider.notifier).setLocale,
    );
  }
}
