import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/remotes/data/remote_json.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';

void _log(String message) {
  if (kDebugMode) debugPrint('remote_store: $message');
}

/// One JSON file per remote in `<documents>/remotes/`.
class RemoteStore {
  RemoteStore({Future<Directory> Function()? baseDir})
    : _baseDir = baseDir ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _baseDir;

  late final Future<Directory> _dir = _baseDir().then(
    (base) => Directory('${base.path}/remotes').create(recursive: true),
  );

  final _chains = <String, Future<void>>{};

  Future<void> _serial(String id, Future<void> Function() op) {
    final next = (_chains[id] ?? Future<void>.value())
        .catchError((_) {})
        .then((_) => op());
    _chains[id] = next;
    return next.whenComplete(() {
      if (identical(_chains[id], next)) _chains.remove(id);
    });
  }

  File _file(Directory dir, String id) => File('${dir.path}/$id.json');

  static String _stem(File f) {
    final name = f.uri.pathSegments.last;
    return name.substring(0, name.length - '.json'.length);
  }

  /// Valid remotes on disk; invalid files are logged and skipped, never
  /// deleted or rewritten.
  Future<List<Remote>> listAll() async {
    final dir = await _dir;
    final result = <Remote>[];
    await for (final e in dir.list()) {
      if (e is! File || !e.path.endsWith('.json')) continue;
      final remote = await _readFile(e);
      if (remote != null) result.add(remote);
    }
    return result;
  }

  Future<Remote?> _readFile(File f) async {
    try {
      final decoded = decodeRemote(jsonDecode(await f.readAsString()));
      switch (decoded) {
        case Ok(:final value):
          if (value.id != _stem(f)) {
            _log('skipping ${f.path}: id does not match file name');
            return null;
          }
          return value;
        case Err(:final message):
          _log('skipping ${f.path}: $message');
          return null;
      }
    } on Object catch (e) {
      _log('skipping ${f.path}: $e');
      return null;
    }
  }

  Future<Remote?> read(String id) async {
    final f = _file(await _dir, id);
    if (!await f.exists()) return null;
    return _readFile(f);
  }

  Future<void> write(Remote r) => _serial(r.id, () async {
    final f = _file(await _dir, r.id);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(encodeRemote(r)), flush: true);
    await tmp.rename(f.path);
  });

  Future<void> delete(String id) => _serial(id, () async {
    final f = _file(await _dir, id);
    if (await f.exists()) await f.delete();
  });
}
