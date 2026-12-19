import 'dart:convert';

import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';

/// Protocol version this app understands.
const int receiverProtocolVersion = 1;

sealed class ReceiverLine {
  const ReceiverLine();
}

class PatternLine extends ReceiverLine {
  const PatternLine(this.pattern);

  final IrPattern pattern;
}

class HelloLine extends ReceiverLine {
  const HelloLine(this.hello);

  final ReceiverHello hello;
}

/// Parses one line from the Receiver. Never throws.
Result<ReceiverLine> parseReceiverLine(String raw) {
  final line = raw.trim();
  if (line.isEmpty || !line.startsWith('{')) return const Err('not json');

  final Object? decoded;
  try {
    decoded = jsonDecode(line);
  } on FormatException {
    return const Err('malformed json');
  }
  if (decoded is! Map<String, dynamic>) return const Err('malformed json');

  final v = decoded['v'];
  if (v is! int || v != receiverProtocolVersion) {
    return Err('unsupported v=$v');
  }

  if (decoded.containsKey('pulses')) {
    final pulses = decoded['pulses'];
    if (pulses is! List || pulses.isEmpty) return const Err('invalid pulses');
    for (final p in pulses) {
      if (p is! int || p <= 0) return const Err('invalid pulses');
    }
    return Ok(PatternLine(IrPattern(pulses.cast<int>())));
  }

  final hello = decoded['hello'];
  if (hello is String) {
    final fw = decoded['fw'];
    return Ok(
      HelloLine(ReceiverHello(name: hello, firmware: fw is String ? fw : null)),
    );
  }

  return const Err('unknown message');
}
