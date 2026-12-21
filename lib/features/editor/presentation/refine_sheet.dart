import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/editor/editor_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/primary_button.dart';

/// Asks for an optional note for "Refine with AI". Resolves to the note
/// (possibly empty), or null if the sheet was dismissed.
Future<String?> showRefineSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _RefineSheet(),
  );
}

class _RefineSheet extends StatefulWidget {
  const _RefineSheet();

  @override
  State<_RefineSheet> createState() => _RefineSheetState();
}

class _RefineSheetState extends State<_RefineSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.editorRefineTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: maxRefineNoteLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.editorRefineNoteHint),
          ),
          const SizedBox(height: 4),
          HelperText(l10n.editorRefineHelper),
          const SizedBox(height: 16),
          PrimaryButton(
            label: l10n.editorRefineAction,
            onPressed: () => Navigator.of(context).pop(_note.text.trim()),
          ),
        ],
      ),
    );
  }
}
