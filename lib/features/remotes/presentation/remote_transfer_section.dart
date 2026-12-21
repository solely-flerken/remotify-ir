import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/features/remotes/data/remote_repository.dart';
import 'package:remotify_ir/features/remotes/data/remote_transfer.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlineButton(
          label: 'Export remotes',
          icon: Icons.upload_file_outlined,
          onPressed: _busy ? null : _export,
        ),
        const SizedBox(height: 12),
        OutlineButton(
          label: 'Import remotes',
          icon: Icons.download_outlined,
          onPressed: _busy ? null : _import,
        ),
        const SizedBox(height: 12),
        const HelperText(
          'Remotes already on this phone are only replaced by a newer copy.',
        ),
      ],
    );
  }

  void _show(String title, String text, [StatusTone tone = StatusTone.done]) {
    if (mounted) {
      widget.status.show(StatusMessage(title: title, text: text, tone: tone));
    }
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    final outcome = await ref.read(remoteTransferProvider).exportAll();
    if (mounted) setState(() => _busy = false);
    switch (outcome) {
      case ExportDone(:final count):
        _show('Export done', 'Exported ${_remotes(count)}');
      case ExportNothing():
        _show('Export', 'No remotes to export', StatusTone.info);
      case ExportFailed():
        _show(
          'Export failed',
          "Couldn't save the file. Try again or pick another place.",
          StatusTone.error,
        );
      case ExportCancelled():
        break;
    }
  }

  Future<void> _import() async {
    setState(() => _busy = true);
    final outcome = await ref.read(remoteTransferProvider).importFile();
    if (mounted) setState(() => _busy = false);
    switch (outcome) {
      case ImportDone(:final result):
        final changed = result.added + result.updated > 0;
        _show(
          changed ? 'Import done' : 'Import',
          _importMessage(result),
          changed ? StatusTone.done : StatusTone.info,
        );
      case ImportFailed():
        _show(
          'Import failed',
          "Couldn't read this file. Pick a JSON file exported from this app.",
          StatusTone.error,
        );
      case ImportCancelled():
        break;
    }
  }
}

String _remotes(int n) => n == 1 ? '1 remote' : '$n remotes';

/// E.g. "Imported 2 remotes, updated 1, 1 already on this phone".
String _importMessage(ImportResult r) {
  final (:added, :updated, :unchanged) = r;
  if (added == 0 && updated == 0) {
    return unchanged == 1
        ? 'This remote is already on this phone'
        : 'All $unchanged remotes are already on this phone';
  }
  return [
    if (added > 0) 'Imported ${_remotes(added)}',
    if (updated > 0)
      added > 0 ? 'updated $updated' : 'Updated ${_remotes(updated)}',
    if (unchanged > 0) '$unchanged already on this phone',
  ].join(', ');
}
