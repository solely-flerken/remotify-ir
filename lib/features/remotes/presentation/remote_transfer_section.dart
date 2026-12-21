import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/remotes/data/remote_repository.dart';
import 'package:remotify_ir/features/remotes/data/remote_transfer.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
import 'package:remotify_ir/l10n/l10n.dart';
import 'package:remotify_ir/shared/widgets/helper_text.dart';
import 'package:remotify_ir/shared/widgets/outline_button.dart';
import 'package:remotify_ir/shared/widgets/status_notice.dart';

/// Export and Import buttons; results are reported through [status].
class RemoteTransferSection extends ConsumerStatefulWidget {
  const RemoteTransferSection({super.key, required this.status});

  final StatusNoticeController status;

  @override
  ConsumerState<RemoteTransferSection> createState() =>
      _RemoteTransferSectionState();
}

class _RemoteTransferSectionState extends ConsumerState<RemoteTransferSection> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlineButton(
          label: l10n.transferExport,
          icon: Icons.upload_file_outlined,
          onPressed: _busy ? null : _export,
        ),
        const SizedBox(height: 12),
        OutlineButton(
          label: l10n.transferImport,
          icon: Icons.download_outlined,
          onPressed: _busy ? null : _import,
        ),
        const SizedBox(height: 12),
        HelperText(l10n.transferHint),
      ],
    );
  }

  void _show(String title, String text, [StatusTone tone = StatusTone.done]) {
    if (mounted) {
      widget.status.show(StatusMessage(title: title, text: text, tone: tone));
    }
  }

  Future<void> _export() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    final outcome = await ref.read(remoteTransferProvider).exportAll();
    if (mounted) setState(() => _busy = false);
    switch (outcome) {
      case ExportDone(:final count):
        _show(l10n.transferExportDone, l10n.transferExported(count));
      case ExportNothing():
        _show(l10n.transferExport, l10n.transferExportNothing, StatusTone.info);
      case ExportFailed():
        _show(
          l10n.transferExportFailed,
          l10n.transferExportFailedText,
          StatusTone.error,
        );
      case ExportCancelled():
        break;
    }
  }

  Future<void> _import() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    final outcome = await ref.read(remoteTransferProvider).importFile();
    if (mounted) setState(() => _busy = false);
    switch (outcome) {
      case ImportDone(:final result):
        final changed = result.added + result.updated > 0;
        _show(
          changed ? l10n.transferImportDone : l10n.transferImportTitle,
          _importMessage(l10n, result),
          changed ? StatusTone.done : StatusTone.info,
        );
      case ImportFailed():
        _show(
          l10n.transferImportFailed,
          l10n.transferImportFailedText,
          StatusTone.error,
        );
      case ImportCancelled():
        break;
    }
  }
}

/// E.g. "Imported 2 remotes, updated 1, 1 already on this phone".
String _importMessage(AppLocalizations l10n, ImportResult r) {
  final (:added, :updated, :unchanged) = r;
  if (added == 0 && updated == 0) return l10n.transferAllPresent(unchanged);
  return [
    if (added > 0) l10n.transferImportedPart(added),
    if (updated > 0)
      added > 0
          ? l10n.transferUpdatedPart(updated)
          : l10n.transferUpdatedFirstPart(updated),
    if (unchanged > 0) l10n.transferUnchangedPart(unchanged),
  ].join(', ');
}
