import 'dart:math';

import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/irdb/domain/ir_code.dart';

/// Parsed protocols [encodeIrCode] can send.
final Set<String> encodableProtocols = _encoders.keys.toSet();

/// What one button press sends, trailing gap included, with the toggled
/// variant for RC5 and RC6; null for an unknown protocol or a malformed code.
IrPattern? encodeIrCode(IrCode code) => switch (code) {
  [final String protocol, final int address, final int command] =>
    _encoders[protocol]?.call(address, command),
  [int _, ...] => _raw(code),
  _ => null,
};

/// By protocol. Address and command follow Flipper Zero's field semantics,
/// since the IR database was recorded with it.
final Map<String, IrPattern Function(int address, int command)> _encoders = {
  'NEC': (a, c) => _nec([(a, 8), (~a, 8), (c, 8), (~c, 8)]),
  'NECext': (a, c) => _nec([(a, 16), (c, 16)]),
  'NEC42': (a, c) => _nec([(a, 13), (~a, 13), (c, 8), (~c, 8)]),
  'NEC42ext': (a, c) => _nec([(a, 26), (c, 16)]),
  'Samsung32': _samsung32,
  'RC5': (a, c) => _rc5(a, c, field: true),
  // Flipper's RC5X command holds the low 6 bits; the cleared field bit is the
  // inverted 7th.
  'RC5X': (a, c) => _rc5(a, c, field: false),
  'RC6': _rc6,
  'SIRC': (a, c) => _sirc(a, c, addressBits: 5),
  'SIRC15': (a, c) => _sirc(a, c, addressBits: 8),
  'SIRC20': (a, c) => _sirc(a, c, addressBits: 13),
  'Kaseikyo': _kaseikyo,
};

IrPattern? _raw(IrCode code) {
  final [frequency, ...pulses] = code;
  if (frequency is! int || frequency <= 0 || pulses.isEmpty) return null;
  if (pulses.any((p) => p is! int || p <= 0)) return null;
  return IrPattern(pulses.cast<int>(), carrierHz: frequency);
}

typedef _Field = (int value, int bits);

Iterable<bool> _lsbFirst(List<_Field> fields) sync* {
  for (final (value, bits) in fields) {
    for (var i = 0; i < bits; i++) {
      yield (value >> i) & 1 == 1;
    }
  }
}

Iterable<bool> _msbFirst(List<_Field> fields) sync* {
  for (final (value, bits) in fields) {
    for (var i = bits - 1; i >= 0; i--) {
      yield (value >> i) & 1 == 1;
    }
  }
}

/// Extends [frame] with silence up to [period] µs from its start, and at
/// least [_minGap].
List<int> _padTo(List<int> frame, int period) {
  final total = frame.fold(0, (sum, d) => sum + d);
  final gap = max(_minGap, period - total);
  if (frame.length.isOdd) return [...frame, gap];
  return [...frame.take(frame.length - 1), frame.last + gap];
}

const _minGap = 10000;

/// Leader, then each bit as a mark and a space whose length carries the bit,
/// then a stop mark.
IrPattern _pulseDistance(
  List<_Field> fields, {
  required int leaderMark,
  required int leaderSpace,
  required int mark,
  required int oneSpace,
  required int period,
}) => IrPattern(
  _padTo([
    leaderMark,
    leaderSpace,
    for (final bit in _lsbFirst(fields)) ...[mark, bit ? oneSpace : mark],
    mark,
  ], period),
  carrierHz: irCarrierHz,
);

IrPattern _nec(List<_Field> fields) => _pulseDistance(
  fields,
  leaderMark: 9000,
  leaderSpace: 4500,
  mark: 560,
  oneSpace: 1690,
  period: 108000,
);

IrPattern _samsung32(int address, int command) => _pulseDistance(
  [(address, 8), (address, 8), (command, 8), (~command, 8)],
  leaderMark: 4500,
  leaderSpace: 4500,
  mark: 550,
  oneSpace: 1650,
  period: 108000,
);

// Flipper packs the address as id << 24 | vendor << 8 | genre1 << 4 | genre2.
// Bytes on air: vendor (LE), vendor parity | genre1, genre2 | command low
// nibble, command high 6 bits | id, XOR of bytes 2-4.
IrPattern _kaseikyo(int address, int command) {
  final vendor = (address >> 8) & 0xFFFF;
  final vendorXor = (vendor & 0xFF) ^ (vendor >> 8);
  final vendorParity = (vendorXor & 0xF) ^ (vendorXor >> 4);
  final genre1 = (address >> 4) & 0xF;
  final genre2 = address & 0xF;
  final id = (address >> 24) & 0x3;
  final b2 = vendorParity | genre1 << 4;
  final b3 = genre2 | (command & 0xF) << 4;
  final b4 = (command >> 4) & 0x3F | id << 6;
  return _pulseDistance(
    [(vendor, 16), (b2, 8), (b3, 8), (b4, 8), (b2 ^ b3 ^ b4, 8)],
    leaderMark: 3456,
    leaderSpace: 1728,
    mark: 432,
    oneSpace: 1296,
    period: 130000,
  );
}

// The mark carries the bit and there is no stop bit. SIRC20's 13 address bits
// are device, then extended. Sony receivers want 3 frames.
IrPattern _sirc(int address, int command, {required int addressBits}) {
  final frame = <int>[2400];
  for (final bit in _lsbFirst([(command, 7), (address, addressBits)])) {
    frame.addAll([600, bit ? 1200 : 600]);
  }
  final padded = _padTo(frame, 45000);
  return IrPattern([...padded, ...padded, ...padded], carrierHz: 40000);
}

/// Merges bi-phase half-bits `(isMark, µs)` into a pattern, dropping any
/// leading space.
List<int> _manchester(List<(bool, int)> halves) {
  final pulses = <int>[];
  for (final (mark, duration) in halves) {
    if (pulses.isEmpty && !mark) continue;
    final lastIsMark = pulses.length.isOdd;
    if (mark == lastIsMark) {
      pulses.last += duration;
    } else {
      pulses.add(duration);
    }
  }
  return pulses;
}

// 1 = space→mark. Start bit, field bit, toggle, address, command.
IrPattern _rc5(int address, int command, {required bool field}) {
  const half = 889;
  List<int> frame({required bool toggle}) => _padTo(
    _manchester([
      for (final bit in [
        true,
        field,
        toggle,
        ..._msbFirst([(address, 5), (command, 6)]),
      ]) ...[(!bit, half), (bit, half)],
    ]),
    113778,
  );
  return IrPattern(
    frame(toggle: false),
    toggled: frame(toggle: true),
    carrierHz: 36000,
  );
}

// Mode 0, 1 = mark→space. Start bit, 3 mode bits, double-length toggle,
// address, command.
IrPattern _rc6(int address, int command) {
  const half = 444;
  List<(bool, int)> bit(bool value, [int length = half]) => [
    (value, length),
    (!value, length),
  ];
  List<int> frame({required bool toggle}) => _padTo(
    _manchester([
      (true, 2666),
      (false, 889),
      ...bit(true),
      for (var i = 0; i < 3; i++) ...bit(false),
      ...bit(toggle, 2 * half),
      for (final b in _msbFirst([(address, 8), (command, 8)])) ...bit(b),
    ]),
    106700,
  );
  return IrPattern(
    frame(toggle: false),
    toggled: frame(toggle: true),
    carrierHz: 36000,
  );
}
