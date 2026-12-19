/// One captured IR frame: alternating mark/space durations in microseconds,
/// starting with a mark.
class IrPattern {
  IrPattern(List<int> pulses) : pulses = List.unmodifiable(pulses);

  final List<int> pulses;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! IrPattern) return false;
    if (pulses.length != other.pulses.length) return false;
    for (var i = 0; i < pulses.length; i++) {
      if (pulses[i] != other.pulses[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(pulses);

  @override
  String toString() =>
      'IrPattern(length: ${pulses.length}, first: ${pulses.take(4).toList()})';
}
