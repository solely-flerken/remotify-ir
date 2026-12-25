import 'dart:io';

import 'irdb_config.dart';

/// Throws a [ProcessException] if git fails.
String git(Directory dir, List<String> args) {
  final result = Process.runSync('git', ['-C', dir.path, ...args]);
  if (result.exitCode != 0) {
    throw ProcessException(
      'git',
      args,
      (result.stderr as String).trim(),
      result.exitCode,
    );
  }
  return (result.stdout as String).trim();
}

/// Null unless [dir] has its own `.git` (not an enclosing repo's) and git
/// succeeds.
String? _query(Directory dir, List<String> args) {
  if (!Directory('${dir.path}/.git').existsSync()) return null;
  try {
    return git(dir, args);
  } on ProcessException {
    return null;
  }
}

bool isIrdbClone(Directory dir) =>
    _query(dir, ['remote', 'get-url', 'origin']) == irdbRepository;

String? commitOf(Directory dir) => _query(dir, ['rev-parse', 'HEAD']);

bool hasCommit(Directory dir, String ref) =>
    _query(dir, ['cat-file', '-e', '$ref^{commit}']) != null;
