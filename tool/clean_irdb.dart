/// Reduces an IRDB clone, in place, to the data the app can use.
library;

import 'dart:convert';
import 'dart:io';

import 'package:remotify_ir/core/utils/list_equals.dart';

import 'ir_clean_report.dart';
import 'ir_cleanup.dart';
import 'ir_counts.dart';
import 'ir_file_parser.dart';
import 'ir_file_writer.dart';
import 'irdb_config.dart';
import 'irdb_files.dart';
import 'irdb_git.dart';

void main(List<String> args) {
  if (args.length > 1) {
    stderr.writeln('Usage: dart run tool/clean_irdb.dart [dir]');
    exitCode = 64;
    return;
  }
  final dir = Directory(args.firstOrNull ?? defaultIrdbDir);
  writeCleanReport(stdout, cleanIrdb(dir));
}

/// Idempotent. Throws a [StateError] if [root] is not an IRDB clone.
CleanStats cleanIrdb(Directory root) {
  if (!isIrdbClone(root)) {
    throw StateError('${root.path} is not an IRDB clone, not cleaning it');
  }
  final stats = CleanStats();
  final entries = walk(root);
  for (final (:entity, path: _, :segments) in entries) {
    if (entity is! Directory) _cleanFile(entity, segments, stats);
  }
  _deleteEmptyDirectories(entries);
  return stats;
}

void _cleanFile(
  FileSystemEntity entity,
  List<String> segments,
  CleanStats stats,
) {
  final drop = pathDrop(segments);
  if (drop != null || entity is! File) {
    stats.droppedFiles.increment(drop ?? FileDrop.notIr);
    entity.deleteSync();
    return;
  }
  final bytes = entity.readAsBytesSync();
  final signals = usableSignals(
    parseIrBytes(bytes),
    onDrop: (reason, signal) {
      stats.droppedEntries.increment(reason);
      if (reason == EntryDrop.unsupportedProtocol) {
        stats.droppedProtocols.increment(signal!.code.first as String);
      }
    },
  );
  if (signals.isEmpty) {
    stats.droppedFiles.increment(FileDrop.nothingUsable);
    entity.deleteSync();
    return;
  }
  final cleaned = utf8.encode(formatIrFile(signals));
  if (listEquals(bytes, cleaned)) {
    stats.unchanged++;
  } else {
    entity.writeAsBytesSync(cleaned);
    stats.rewritten++;
  }
}

void _deleteEmptyDirectories(List<TreeEntry> entries) {
  for (final (:entity, path: _, segments: _) in entries.reversed) {
    if (entity is Directory && entity.listSync().isEmpty) entity.deleteSync();
  }
}
