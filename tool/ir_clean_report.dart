import 'ir_cleanup.dart';
import 'ir_counts.dart';

void writeCleanReport(StringSink out, CleanStats stats) {
  out
    ..writeln('== Cleanup ==')
    ..writeln('files kept unchanged: ${stats.unchanged}')
    ..writeln('files rewritten: ${stats.rewritten}');
  _writeSection(out, 'files deleted', {
    for (final MapEntry(:key, :value) in stats.droppedFiles.entries)
      key.description: value,
  });
  _writeSection(out, 'entries dropped', {
    for (final MapEntry(:key, :value) in stats.droppedEntries.entries)
      key.description: value,
  });
  _writeSection(out, 'entries dropped by protocol', stats.droppedProtocols);
}

void _writeSection(StringSink out, String title, Map<String, int> counts) {
  out.writeln('$title: ${counts.total}');
  writeCounts(out, counts, indent: '  ');
}
