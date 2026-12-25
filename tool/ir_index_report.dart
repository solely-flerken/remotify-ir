import 'dart:io';

import 'package:remotify_ir/features/irdb/domain/ir_code.dart';
import 'package:remotify_ir/features/irdb/domain/ir_name_labels.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

import 'ir_counts.dart';
import 'ir_index.dart';

const _topCount = 40;

void writeReport(StringSink out, IrIndex index, List<int> bytes) {
  _writeTotals(out, index, bytes);
  _writeCodeTypes(out, index);
  _writeDeviceTypes(out, index);
  _writeLabels(out, index);
}

void _writeTotals(StringSink out, IrIndex index, List<int> bytes) {
  final codes = index.codeSets.fold(0, (sum, set) => sum + set.length);
  out
    ..writeln('== Totals ==')
    ..writeln('devices: ${index.devices.length}')
    ..writeln('unique code sets: ${index.codeSets.length}')
    ..writeln('total codes (in unique sets): $codes')
    ..writeln('output size: ${_size(bytes.length)}')
    ..writeln('gzipped size: ${_size(gzip.encode(bytes).length)}');
}

String _size(int bytes) =>
    '$bytes bytes (${(bytes / 1024).toStringAsFixed(1)} KB)';

void _writeCodeTypes(StringSink out, IrIndex index) {
  final protocols = <String, int>{};
  var raw = 0;
  for (final set in index.codeSets) {
    for (final [_, code as List<Object>] in set) {
      if (code.isParsed) {
        protocols.increment(code.first as String);
      } else {
        raw++;
      }
    }
  }
  final parsed = protocols.total;
  out
    ..writeln('\n== Codes (in unique sets) ==')
    ..writeln('parsed: $parsed')
    ..writeln('raw: $raw')
    ..writeln('\n== Protocols (share of parsed codes) ==');
  writeCounts(
    out,
    protocols,
    format: (protocol, count) =>
        '$protocol: $count (${(count * 100 / parsed).toStringAsFixed(1)}%)',
  );
}

void _writeDeviceTypes(StringSink out, IrIndex index) {
  final devices = <String, int>{};
  final brands = <String, Set<String>>{};
  for (final (:name, set: _) in index.devices) {
    devices.increment(name.type);
    brands.putIfAbsent(name.type, () => {}).add(name.brand.toLowerCase());
  }
  out.writeln('\n== Device types (devices / brands) ==');
  writeCounts(
    out,
    devices,
    format: (type, count) => '$type: $count / ${brands[type]!.length}',
  );
}

void _writeLabels(StringSink out, IrIndex index) {
  final coverage = {
    for (final label in Label.values)
      if (label != Label.none) label.name: 0,
  };
  final unlabelled = <String, int>{};
  for (final set in index.codeSets) {
    final covered = <Label>{};
    for (final [name as String, _] in set) {
      final label = labelForIrName(name);
      if (label == null) {
        unlabelled.increment(name.toLowerCase());
      } else {
        covered.add(label);
      }
    }
    for (final label in covered) {
      coverage.increment(label.name);
    }
  }
  out.writeln('\n== Label coverage (code sets containing each label) ==');
  writeCounts(out, coverage);
  final missing = coverage.keys.where((label) => coverage[label] == 0);
  out
    ..writeln('zero coverage: ${missing.isEmpty ? 'none' : missing.join(', ')}')
    ..writeln(
      '\n== Top $_topCount names without a label (code sets containing each) ==',
    );
  writeCounts(out, unlabelled, take: _topCount);
}
