import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/editor/editor_providers.dart';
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
          Text('Refine with AI', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: maxRefineNoteLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What should change? (optional)',
            ),
          ),
          const SizedBox(height: 4),
          const HelperText('Leave empty to re-check against the photo.'),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Refine',
            onPressed: () => Navigator.of(context).pop(_note.text.trim()),
          ),
        ],
      ),
    );
  }
}
