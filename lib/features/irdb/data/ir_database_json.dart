import 'dart:convert';
import 'dart:typed_data';

import 'package:remotify_ir/features/irdb/domain/ir_database.dart';

/// Decodes assets/ir_index.json, as written by tool/build_ir_index.dart.
/// Throws on any other format.
IrDatabase decodeIrDatabase(Uint8List bytes) {
  final root =
      utf8.decoder.fuse(const JsonDecoder()).convert(bytes)
          as Map<String, Object?>;
  return IrDatabase(
    codeSets: [
      for (final set in root['codeSets'] as List<Object?>)
        [
          for (final signal in set as List<Object?>)
            if (signal case [final String name, final List<Object?> code])
              [name, List<Object>.from(code)]
            else
              throw FormatException('Not a named code', signal),
        ],
    ],
    devices: [
      for (final device in root['devices'] as List<Object?>)
        if (device case {
          'type': final String type,
          'brand': final String brand,
          'model': final String model,
          'set': final int set,
        })
          (type: type, brand: brand, model: model, set: set)
        else
          throw FormatException('Not a device', device),
    ],
  );
}
