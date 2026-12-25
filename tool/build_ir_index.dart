/// Builds a compact JSON index from a cleaned clone of Flipper-IRDB.
///
/// The output depends only on the content and commit of the clone.
library;

import 'dart:convert';
import 'dart:io';

import 'package:remotify_ir/features/irdb/domain/ir_code.dart';

import 'ir_cleanup.dart';
import 'ir_file_parser.dart';
import 'ir_index.dart';
import 'ir_index_report.dart';
import 'irdb_config.dart';
import 'irdb_files.dart';
import 'irdb_git.dart';

import 'package:remotify_ir/features/remotes/domain/device_type.dart';

void main(List<String> args) {
  if (args.length > 2) {
    stderr.writeln('Usage: dart run tool/build_ir_index.dart [dir] [out-file]');
    exitCode = 64;
    return;
  }
  final root = Directory(args.firstOrNull ?? defaultIrdbDir);
  if (!root.existsSync()) {
    stderr.writeln('Directory not found: ${root.path}');
    exitCode = 66;
    return;
  }
  final output = File(args.length > 1 ? args[1] : defaultIndexFile);
  buildIrIndex(root, output, stdout);
}

/// Throws a [StateError] on anything the clean stage would drop.
void buildIrIndex(Directory root, File output, StringSink report) {
  final index = _buildIndex(root);
  final bytes = _encode(index, commitOf(root));
  output
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);
  writeReport(report, index, bytes);
}

IrIndex _buildIndex(Directory root) {
  final index = IrIndex();
  for (final (:entity, path: _, :segments) in walk(root)) {
    if (entity is Directory) continue;
    if (entity is! File || pathDrop(segments) != null) {
      _notCleaned(entity.path);
    }
    final device = _deviceOf(segments);
    if (!deviceTypes.contains(device.type)) {
      throw StateError(
        'Unknown device type "${device.type}"; add it to deviceTypes',
      );
    }
    index.addDevice(device, _codeSetOf(entity));
  }
  index.devices.sort(_compareDevices);
  return index;
}

Never _notCleaned(String path) =>
    throw StateError('$path is not cleaned; run clean_irdb.dart first');

CodeSet _codeSetOf(File file) {
  final usable = usableSignals(
    parseIrBytes(file.readAsBytesSync()),
    onDrop: (_, _) => _notCleaned(file.path),
  );
  if (usable.isEmpty) _notCleaned(file.path);
  return [
    for (final signal in usable) [signal.name, signal.code],
  ];
}

/// Path layout: `<Category>/<Brand>/<rest...>.ir`, brand folder optional.
DeviceName _deviceOf(List<String> path) {
  final fileName = path.last.substring(
    0,
    path.last.length - irExtension.length,
  );
  final hasBrand = path.length > 2;
  return (
    type: _deviceType(path.first),
    brand: (hasBrand ? path[1] : fileName).trim(),
    model: hasBrand
        ? [...path.sublist(2, path.length - 1), fileName].join('/')
        : fileName,
  );
}

/// Singular slug: "boxes" → "box"; a final s after s or u is kept
/// (miscellaneous).
String _deviceType(String category) {
  final slug = category.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');
  if (slug.endsWith('xes')) return slug.substring(0, slug.length - 2);
  return slug.replaceFirst(RegExp(r'(?<![su])s$'), '');
}

/// Compares every field, leaving no ties, because List.sort is not stable.
int _compareDevices(Device a, Device b) {
  var result = a.name.type.compareTo(b.name.type);
  if (result != 0) return result;
  result = a.name.brand.toLowerCase().compareTo(b.name.brand.toLowerCase());
  if (result != 0) return result;
  result = a.name.model.compareTo(b.name.model);
  if (result != 0) return result;
  result = a.name.brand.compareTo(b.name.brand);
  return result != 0 ? result : a.set.compareTo(b.set);
}

List<int> _encode(IrIndex index, String? commit) => utf8.encode(
  jsonEncode({
    'source': {'repo': irdbRepository, 'commit': commit, 'license': 'CC0-1.0'},
    'codeSets': index.codeSets,
    'devices': [
      for (final device in index.devices)
        {
          'type': device.name.type,
          'brand': device.name.brand,
          'model': device.name.model,
          'set': device.set,
        },
    ],
  }),
);
