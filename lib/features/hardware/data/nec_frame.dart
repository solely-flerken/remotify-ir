import 'dart:math';

const int _headerMark = 9000;
const int _headerSpace = 4500;
const int _bitMark = 560;
const int _zeroSpace = 560;
const int _oneSpace = 1690;
const int _stopMark = 560;

List<int> _jitter(List<int> entries, Random? random, double jitter) {
  final r = random ?? Random();
  return [
    for (final e in entries)
      (e * (1 + (r.nextDouble() * 2 - 1) * jitter)).round(),
  ];
}

/// Synthesises a NEC frame (67 entries, ending with a mark) with timing jitter.
List<int> necFrame(
  int command, {
  int address = 0x00,
  Random? random,
  double jitter = 0.05,
}) {
  final bytes = [
    address & 0xFF,
    ~address & 0xFF,
    command & 0xFF,
    ~command & 0xFF,
  ];
  final entries = <int>[_headerMark, _headerSpace];
  for (final byte in bytes) {
    for (var i = 0; i < 8; i++) {
      final bit = (byte >> i) & 1 == 1;
      entries
        ..add(_bitMark)
        ..add(bit ? _oneSpace : _zeroSpace);
    }
  }
  entries.add(_stopMark);
  return _jitter(entries, random, jitter);
}

/// Synthesises a NEC repeat frame (3 entries) with timing jitter.
List<int> necRepeatFrame({Random? random, double jitter = 0.05}) =>
    _jitter(const [_headerMark, 2250, _stopMark], random, jitter);
