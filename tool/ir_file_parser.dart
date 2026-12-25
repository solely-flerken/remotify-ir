import 'dart:convert';

import 'package:remotify_ir/features/irdb/domain/ir_code.dart';

typedef IrSignal = ({String name, IrCode code, String? dutyCycle});

typedef IrFile = ({List<IrSignal> signals, int malformed});

final RegExp _whitespace = RegExp(r'\s+');

IrFile parseIrBytes(List<int> bytes) {
  final content = utf8.decode(bytes, allowMalformed: true);
  final signals = <IrSignal>[];
  var malformed = 0;
  for (final fields in _entries(content)) {
    final name = fields['name'] ?? '';
    final code = _codeOf(fields);
    if (name.isEmpty || code == null) {
      malformed++;
    } else {
      signals.add((name: name, code: code, dutyCycle: fields['duty_cycle']));
    }
  }
  return (signals: signals, malformed: malformed);
}

/// Comment lines are ignored because they also occur inside entries. An entry
/// ends at the next `name` key or at a repeated key.
Iterable<Map<String, String>> _entries(String content) sync* {
  var fields = <String, String>{};
  for (final rawLine in LineSplitter.split(content)) {
    final line = rawLine.trim();
    final colon = line.indexOf(':');
    if (line.startsWith('#') || colon < 0) continue;
    final key = line.substring(0, colon).trim();
    if (key == 'name' || fields.containsKey(key)) {
      if (_isSignal(fields)) yield fields;
      fields = {};
    }
    fields[key] = line.substring(colon + 1).trim();
  }
  if (_isSignal(fields)) yield fields;
}

bool _isSignal(Map<String, String> fields) =>
    fields.containsKey('name') || fields.containsKey('type');

List<Object>? _codeOf(Map<String, String> fields) => switch (fields['type']) {
  'parsed' => _parsedCode(fields),
  'raw' => _rawCode(fields),
  _ => null,
};

List<Object>? _parsedCode(Map<String, String> fields) {
  final protocol = fields['protocol'] ?? '';
  final address = _littleEndian(fields['address']);
  final command = _littleEndian(fields['command']);
  if (protocol.isEmpty || address == null || command == null) return null;
  return [protocol, address, command];
}

/// Little-endian, space separated hex bytes.
int? _littleEndian(String? hexBytes) {
  if (hexBytes == null || hexBytes.isEmpty) return null;
  var value = 0;
  var shift = 0;
  final tokens = hexBytes.split(_whitespace);
  if (tokens.length > 4) return null;
  for (final token in tokens) {
    final byte = int.tryParse(token, radix: 16);
    if (byte == null || byte < 0 || byte > 0xFF) return null;
    value |= byte << shift;
    shift += 8;
  }
  return value;
}

List<Object>? _rawCode(Map<String, String> fields) {
  final frequency = int.tryParse(fields['frequency'] ?? '');
  final data = fields['data'];
  if (frequency == null || data == null) return null;
  final code = <Object>[frequency];
  for (final token in data.split(_whitespace).where((t) => t.isNotEmpty)) {
    final duration = int.tryParse(token);
    if (duration == null) return null;
    code.add(duration.abs());
  }
  return code;
}
