/// Fetches, cleans and indexes the IR database in one go.
library;

import 'dart:io';

import 'build_ir_index.dart';
import 'clean_irdb.dart';
import 'fetch_irdb.dart';
import 'ir_clean_report.dart';
import 'irdb_config.dart';

void main(List<String> args) {
  final parsed = parseFetchArgs(args);
  if (parsed == null || parsed.rest.isNotEmpty) {
    stderr.writeln(
      'Usage: dart run tool/update_ir_index.dart [--commit <sha>|--latest]',
    );
    exitCode = 64;
    return;
  }
  final dir = Directory(defaultIrdbDir);
  fetchIrdb(dir, ref: parsed.ref);
  stdout.writeln();
  writeCleanReport(stdout, cleanIrdb(dir));
  stdout.writeln();
  buildIrIndex(dir, File(defaultIndexFile), stdout);
}
