import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/features/remotes/presentation/remote_transfer_section.dart';
import 'package:remotify_ir/features/settings/presentation/api_key_section.dart';
import 'package:remotify_ir/features/settings/presentation/language_picker.dart';
import 'package:remotify_ir/features/settings/presentation/settings_link_row.dart';
import 'package:remotify_ir/features/settings/presentation/settings_value_row.dart';
import 'package:remotify_ir/features/settings/settings_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_header.dart';
import 'package:remotify_ir/shared/widgets/status_notice.dart';

final Uri _privacyPolicyUri = Uri.parse(
  'https://solely-flerken.github.io/remotify-ir/privacy',
);

const double _aboutRowHeight = 56;

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _status = StatusNoticeController();

  @override
  void dispose() {
    _status.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final packageInfo = ref.watch(packageInfoProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: l10n.settingsTitle,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: context.pop,
              ),
            ),
            StatusNotice(controller: _status),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 24, bottom: 24),
                children: [
                  _SectionHeader(l10n.settingsAppearanceHeader),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsThemeLabel,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<ThemeMode>(
                          expandedInsets: EdgeInsets.zero,
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: const Icon(Icons.brightness_auto_outlined),
                              label: Text(l10n.settingsThemeSystem),
                              tooltip: l10n.settingsThemeSystemTooltip,
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: const Icon(Icons.light_mode_outlined),
                              label: Text(l10n.settingsThemeLight),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: const Icon(Icons.dark_mode_outlined),
                              label: Text(l10n.settingsThemeDark),
                            ),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (s) => ref
                              .read(settingsProvider.notifier)
                              .setThemeMode(s.single),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          l10n.settingsLanguageLabel,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        const LanguagePicker(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _SectionHeader(l10n.settingsAiHeader),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ApiKeySection(status: _status),
                  ),
                  const SizedBox(height: 32),
                  _SectionHeader(l10n.settingsDataHeader),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: RemoteTransferSection(status: _status),
                  ),
                  const SizedBox(height: 32),
                  _SectionHeader(l10n.settingsAboutHeader),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        SizedBox(
                          height: _aboutRowHeight,
                          child: SettingsValueRow(
                            label: l10n.settingsVersionLabel,
                            value:
                                '${packageInfo.version} (${packageInfo.buildNumber})',
                          ),
                        ),
                        const _RowDivider(),
                        SettingsLinkRow(
                          label: l10n.settingsPrivacyPolicyLabel,
                          uri: _privacyPolicyUri,
                          height: _aboutRowHeight,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The hairline between two rows of the About list.
class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Text(
      text,
      style: MonoTextTheme.of(context).caps
          .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
