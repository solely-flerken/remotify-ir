import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';
import 'package:remotify_ir/features/generation/data/anthropic_config.dart';
import 'package:remotify_ir/features/generation/data/api_key_checker.dart';
import 'package:remotify_ir/features/generation/generation_providers.dart';
import 'package:remotify_ir/features/settings/presentation/api_key_console_link.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/app_sheet.dart';
import 'package:remotify_ir/shared/widgets/inline_alert.dart';

final RegExp _whitespace = RegExp(r'\s');

/// Asks for an Anthropic API key, checks it and saves it. Resolves to true if
/// a key was saved; only an accepted key is.
Future<bool> showApiKeySheet(BuildContext context) async {
  final saved = await showAppSheet<bool>(
    context,
    builder: (_) => const _ApiKeySheet(),
  );
  return saved ?? false;
}

enum _KeyError { rejected, unchecked, saveFailed }

class _ApiKeySheet extends ConsumerStatefulWidget {
  const _ApiKeySheet();

  @override
  ConsumerState<_ApiKeySheet> createState() => _ApiKeySheetState();
}

class _ApiKeySheetState extends ConsumerState<_ApiKeySheet> {
  final _input = TextEditingController();
  bool _obscured = true;
  bool _checking = false;
  _KeyError? _error;

  /// Pasted keys often carry spaces and line breaks.
  String get _key => _input.text.replaceAll(_whitespace, '');

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _key;
    if (key.isEmpty || _checking) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    final route = ModalRoute.of(context)!;
    final result = await ref.read(apiKeyCheckerProvider).check(key);
    // Dismissed meanwhile (maybe still sliding out): drop the result.
    if (!mounted || !route.isCurrent) return;
    switch (result) {
      case ApiKeyCheck.accepted:
        break;
      case ApiKeyCheck.rejected:
        return _fail(_KeyError.rejected);
      case ApiKeyCheck.unchecked:
        return _fail(_KeyError.unchecked);
    }
    try {
      await ref.read(apiKeyProvider.notifier).save(key);
    } catch (_) {
      if (!mounted || !route.isCurrent) return;
      return _fail(_KeyError.saveFailed);
    }
    if (!mounted || !route.isCurrent) return;
    Navigator.of(context).pop(true);
  }

  void _fail(_KeyError error) {
    setState(() {
      _checking = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final error = _error;
    // Held while the sheet is open, so the client outlives a running check.
    ref.watch(apiKeyCheckerProvider);
    return AppSheet(
      title: l10n.apiKeyLabel,
      actionLabel: _checking ? l10n.apiKeyChecking : l10n.apiKeySave,
      onAction: _checking || _key.isEmpty ? null : _save,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _input,
            // Read-only, not disabled, while checking: a disabled field
            // loses focus and the keyboard, which an error would then need
            // back.
            readOnly: _checking,
            autofocus: true,
            obscureText: _obscured,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.visiblePassword,
            style: MonoTextTheme.of(context).body.copyWith(
              color: _checking ? theme.disabledColor : null,
            ),
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              hintText: '$anthropicKeyPrefix…',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscured
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                tooltip: _obscured ? l10n.apiKeyShow : l10n.apiKeyHide,
                onPressed: () => setState(() => _obscured = !_obscured),
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            InlineAlert(switch (error) {
              _KeyError.rejected => l10n.apiKeyRejected,
              _KeyError.unchecked => l10n.apiKeyUnchecked,
              _KeyError.saveFailed => l10n.apiKeySaveFailed,
            }),
          ],
          const SizedBox(height: 4),
          const Center(child: ApiKeyConsoleLink()),
          const SizedBox(height: 4),
          HelperText(l10n.apiKeyHint),
        ],
      ),
    );
  }
}
