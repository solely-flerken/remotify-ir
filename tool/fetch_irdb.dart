/// Provides a pristine shallow clone of Flipper-IRDB.
library;

import 'dart:io';

import 'irdb_config.dart';
import 'irdb_git.dart';

typedef FetchArgs = ({String ref, List<String> rest});

void main(List<String> args) {
  final parsed = parseFetchArgs(args);
  if (parsed == null || parsed.rest.length > 1) {
    stderr.writeln(
      'Usage: dart run tool/fetch_irdb.dart [--commit <sha>|--latest] [dir]',
    );
    exitCode = 64;
    return;
  }
  final dir = parsed.rest.firstOrNull ?? defaultIrdbDir;
  fetchIrdb(Directory(dir), ref: parsed.ref);
}

FetchArgs? parseFetchArgs(List<String> args) {
  String? ref;
  final rest = <String>[];
  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (!arg.startsWith('--')) {
      rest.add(arg);
      continue;
    }
    if (ref != null) return null;
    if (arg == '--latest') {
      ref = irdbMainBranch;
    } else if (arg == '--commit' && i + 1 < args.length) {
      ref = args[++i];
    } else {
      return null;
    }
  }
  return (ref: ref ?? pinnedIrdbCommit, rest: rest);
}

/// Checks out [ref] pristine, undoing any earlier cleanup. Uses the network
/// only for [irdbMainBranch] or a commit not held yet. Throws a [StateError] if
/// [dir] holds something else.
void fetchIrdb(Directory dir, {required String ref}) {
  if (!dir.existsSync() || dir.listSync().isEmpty) {
    _init(dir);
  } else if (!isIrdbClone(dir)) {
    throw StateError('${dir.path} is not an IRDB clone, not overwriting it');
  }
  var target = ref;
  if (ref == irdbMainBranch || !hasCommit(dir, ref)) {
    stdout.writeln('Fetching $ref from $irdbRepository');
    git(dir, ['fetch', '--quiet', '--depth', '1', 'origin', ref]);
    target = 'FETCH_HEAD';
  }
  git(dir, ['checkout', '--force', '--quiet', target]);
  git(dir, ['clean', '--quiet', '-ffdx']);
  stdout.writeln('Checked out ${commitOf(dir)} in ${dir.path}');
}

void _init(Directory dir) {
  dir.createSync(recursive: true);
  git(dir, ['init', '--quiet']);
  // Same bytes on every platform, so clean and build stay idempotent.
  git(dir, ['config', 'core.autocrlf', 'false']);
  git(dir, ['config', 'core.longpaths', 'true']);
  git(dir, ['remote', 'add', 'origin', irdbRepository]);
}
