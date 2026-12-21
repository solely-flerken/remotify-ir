import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/remotes/data/remote_json.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';

const String remoteBundleFormat = 'remotify-remotes';

const int remoteBundleVersion = 1;

void _log(String message) {
  if (kDebugMode) debugPrint('remote_bundle_json: $message');
}

String encodeRemoteBundle(List<Remote> remotes, DateTime now) {
  return const JsonEncoder.withIndent('  ').convert({
    'format': remoteBundleFormat,
    'formatVersion': remoteBundleVersion,
    'exportedAt': now.toUtc().toIso8601String(),
    'remotes': [for (final r in remotes) encodeRemote(r)],
  });
}

/// Decodes an export file, or a single remote file as stored on disk.
///
/// Invalid entries are skipped; fails if none remain.
Result<List<Remote>> decodeRemoteBundle(String text) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException catch (e) {
    return Err('not valid JSON: ${e.message}');
  }
  if (json is! Map) return const Err('not a remotes file');

  final List<Object?> entries;
  if (json.containsKey('schemaVersion')) {
    entries = [json];
  } else {
    if (json['format'] != remoteBundleFormat) {
      return const Err('not a remotes file');
    }
    final version = json['formatVersion'];
    if (version is! int || version < 1) return const Err('bad formatVersion');
    if (version > remoteBundleVersion) {
      return Err('unsupported formatVersion $version');
    }
    final raw = json['remotes'];
    if (raw is! List) return const Err('missing remotes');
    entries = raw;
  }

  final remotes = <Remote>[];
  for (final entry in entries) {
    switch (decodeRemote(entry)) {
      case Ok(:final value):
        remotes.add(value);
      case Err(:final message):
        _log('skipping invalid remote: $message');
    }
  }
  if (remotes.isEmpty) return const Err('no valid remotes');
  return Ok(remotes);
}
