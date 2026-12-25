import 'package:remotify_ir/features/irdb/domain/ir_code.dart';

import 'ir_file_parser.dart';

const _defaultDutyCycle = '0.330000';

String formatIrFile(List<IrSignal> signals) {
  final out = StringBuffer()
    ..writeln('Filetype: IR signals file')
    ..writeln('Version: 1');
  for (final signal in signals) {
    out
      ..writeln('# ')
      ..writeln('name: ${signal.name}');
    final code = signal.code;
    if (code.isParsed) {
      _writeParsed(out, code);
    } else {
      _writeRaw(out, code, signal.dutyCycle ?? _defaultDutyCycle);
    }
  }
  return out.toString();
}

void _writeParsed(StringSink out, IrCode code) {
  out
    ..writeln('type: parsed')
    ..writeln('protocol: ${code[0]}')
    ..writeln('address: ${_hexBytes(code[1] as int)}')
    ..writeln('command: ${_hexBytes(code[2] as int)}');
}

void _writeRaw(StringSink out, IrCode code, String dutyCycle) {
  out
    ..writeln('type: raw')
    ..writeln('frequency: ${code.first}')
    ..writeln('duty_cycle: $dutyCycle')
    ..writeln('data: ${code.skip(1).join(' ')}');
}

String _hexBytes(int value) => [
  for (var shift = 0; shift < 32; shift += 8)
    ((value >> shift) & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase(),
].join(' ');
