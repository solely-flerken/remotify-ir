import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/connectivity.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/features/generation/data/anthropic_config.dart';
import 'package:remotify_ir/features/generation/data/generation_route.dart';
import 'package:remotify_ir/features/generation/generation_providers.dart';
import 'package:remotify_ir/features/settings/presentation/api_key_console_link.dart';
import 'package:remotify_ir/features/settings/presentation/api_key_sheet.dart';
import 'package:remotify_ir/features/settings/presentation/free_quota_card.dart';
import 'package:remotify_ir/features/settings/presentation/settings_value_row.dart';
import 'package:remotify_ir/features/settings/presentation/usage_card.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/outline_button.dart';
import 'package:remotify_ir/shared/widgets/status_notice.dart';

/// The Anthropic API key and its Add, Change and Remove buttons; results are
/// reported through [status]. A card says what generations use right now.
class ApiKeySection extends ConsumerStatefulWidget {
  const ApiKeySection({super.key, required this.status});

  final StatusNoticeController status;

  @override
  ConsumerState<ApiKeySection> createState() => _ApiKeySectionState();
}

class _ApiKeySectionState extends ConsumerState<ApiKeySection>
    with AutomaticKeepAliveClientMixin {
  // The list must not drop this while the key sheet's keyboard shrinks it, or
  // the sheet's result would go unreported.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final apiKey = ref.watch(apiKeyProvider);
    final online = ref.watch(isOnlineProvider);
    const sharedRowPadding = EdgeInsets.symmetric(horizontal: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._usage(apiKey),
        if (apiKey == null)
          OutlineButton(
            label: l10n.apiKeyAdd,
            icon: Icons.key_outlined,
            onPressed: online ? _edit : null,
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlineButton(
                  label: l10n.apiKeyChange,
                  icon: Icons.edit_outlined,
                  padding: sharedRowPadding,
                  onPressed: online ? _edit : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlineButton(
                  label: l10n.apiKeyRemove,
                  icon: Icons.delete_outline,
                  padding: sharedRowPadding,
                  onPressed: () => _remove(apiKey),
                ),
              ),
            ],
          ),
        const SizedBox(height: 4),
        const Center(child: ApiKeyConsoleLink()),
        const SizedBox(height: 4),
        HelperText(l10n.apiKeyHint),
      ],
    );
  }

  List<Widget> _usage(String? apiKey) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final quota = ref.watch(freeQuotaProvider);
    return switch (ref.watch(generationRouteProvider)) {
      OwnKeyRoute() when apiKey != null => [
        UsageCard(
          label: l10n.apiKeyInUse,
          children: [
            Text(
              _masked(apiKey),
              style: MonoTextTheme.of(context).strong.copyWith(fontSize: 16),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
      GatewayRoute() when quota != null => [
        FreeQuotaCard(quota: quota),
        const SizedBox(height: 24),
        Text(
          l10n.freeQuotaUseOwnKey,
          style: theme.textTheme.bodyLarge!.copyWith(height: 1.5),
        ),
        const SizedBox(height: 12),
      ],
      _ => [
        SettingsValueRow(label: l10n.apiKeyLabel, value: l10n.apiKeyNotSet),
        const SizedBox(height: 16),
      ],
    };
  }

  /// Enough to tell keys apart without showing one.
  static String _masked(String key) {
    if (key.length < 12) return '••••';
    final prefix = key.startsWith(anthropicKeyPrefix) ? anthropicKeyPrefix : '';
    return '$prefix…${key.substring(key.length - 4)}';
  }

  void _show(
    String text, {
    StatusTone tone = StatusTone.done,
    StatusAction? action,
  }) {
    if (!mounted) return;
    widget.status.show(
      StatusMessage(
        title: context.l10n.apiKeyLabel,
        text: text,
        tone: tone,
        action: action,
      ),
    );
  }

  Future<void> _edit() async {
    final saved = await showApiKeySheet(context);
    if (saved && mounted) _show(context.l10n.apiKeySaved);
  }

  Future<void> _remove(String previous) async {
    final l10n = context.l10n;
    try {
      await ref.read(apiKeyProvider.notifier).clear();
    } catch (_) {
      _show(l10n.apiKeyRemoveFailed, tone: StatusTone.error);
      return;
    }
    _show(
      l10n.apiKeyRemoved,
      action: (label: l10n.commonUndo, onPressed: () => _restore(previous)),
    );
  }

  Future<void> _restore(String key) async {
    if (!mounted) return;
    final l10n = context.l10n;
    try {
      await ref.read(apiKeyProvider.notifier).save(key);
    } catch (_) {
      _show(l10n.apiKeySaveFailed, tone: StatusTone.error);
    }
  }
}
