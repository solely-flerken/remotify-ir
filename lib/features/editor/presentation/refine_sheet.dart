import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/editor/editor_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/app_sheet.dart';
import 'package:remotify_ir/shared/widgets/app_text_field.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';

/// Asks for an optional note for "Refine with AI". Resolves to the note
/// (possibly empty), or null if the sheet was dismissed.
Future<String?> showRefineSheet(BuildContext context) {
  return showAppSheet<String>(context, builder: (_) => const _RefineSheet());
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
    final l10n = context.l10n;
    return AppSheet(
      title: l10n.editorRefineTitle,
      actionLabel: l10n.editorRefineAction,
      onAction: () => Navigator.of(context).pop(_note.text.trim()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: maxRefineNoteLength,
            textCapitalization: TextCapitalization.sentences,
            hintText: l10n.editorRefineNoteHint,
          ),
          const SizedBox(height: 4),
          HelperText(l10n.editorRefineHelper),
        ],
      ),
    );
  }
}
