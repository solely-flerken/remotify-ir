import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/remotes/data/remote_bundle_json.dart';
import 'package:remotify_ir/features/remotes/data/remote_repository.dart';

sealed class ExportOutcome {
  const ExportOutcome();
}

final class ExportDone extends ExportOutcome {
  const ExportDone(this.count);
  final int count;
}

final class ExportNothing extends ExportOutcome {
  const ExportNothing();
}

final class ExportCancelled extends ExportOutcome {
  const ExportCancelled();
}

final class ExportFailed extends ExportOutcome {
  const ExportFailed();
}

sealed class ImportOutcome {
  const ImportOutcome();
}

final class ImportDone extends ImportOutcome {
  const ImportDone(this.result);
  final ImportResult result;
}

final class ImportCancelled extends ImportOutcome {
  const ImportCancelled();
}

final class ImportFailed extends ImportOutcome {
  const ImportFailed();
}

void _log(String message) {
  if (kDebugMode) debugPrint('remote_transfer: $message');
}

/// Exports remotes to, and imports them from, a user-picked JSON file.
class RemoteTransfer {
  RemoteTransfer(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final RemoteRepository _repo;
  final DateTime Function() _clock;

  Future<ExportOutcome> exportAll() async {
    try {
      final remotes = await _repo.all();
      if (remotes.isEmpty) return const ExportNothing();
      final now = _clock();
      final day = now.toUtc().toIso8601String().substring(0, 10);
      final bytes = Uint8List.fromList(
        utf8.encode(encodeRemoteBundle(remotes, now)),
      );
      final saved = await FilePicker.saveFile(
        dialogTitle: 'Export remotes',
        fileName: 'remotify-remotes-$day.json',
        mimeType: 'application/json',
        bytes: bytes,
      );
      if (saved == null) return const ExportCancelled();
      return ExportDone(remotes.length);
    } on Object catch (e) {
      _log('export failed: $e');
      return const ExportFailed();
    }
  }

  Future<ImportOutcome> importFile() async {
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: 'Import remotes',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (file == null) return const ImportCancelled();
      final text = utf8.decode(await file.readAsBytes());
      switch (decodeRemoteBundle(text)) {
        case Ok(:final value):
          return ImportDone(await _repo.importAll(value));
        case Err(:final message):
          _log('import rejected: $message');
          return const ImportFailed();
      }
    } on Object catch (e) {
      _log('import failed: $e');
      return const ImportFailed();
    }
  }
}
