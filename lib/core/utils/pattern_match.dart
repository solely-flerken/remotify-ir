import 'dart:math' as math;

import 'package:remotify_ir/core/constants.dart';

/// Pure helpers for judging captured IR patterns.
abstract final class PatternMatch {
  /// A pattern is valid when it has at least [minPatternEntries] entries; this
  /// drops NEC repeat frames and noise.
  static bool isValid(List<int> pulses) => pulses.length >= minPatternEntries;

  /// Whether [a] and [b] are the same signal: equal length and every entry
  /// within [tolerance] (relative to the smaller entry).
  static bool matches(
    List<int> a,
    List<int> b, {
    double tolerance = patternMatchTolerance,
  }) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > tolerance * math.min(a[i], b[i])) return false;
    }
    return true;
  }

  /// Whether [now] falls within [window] after [lastAcceptedAt].
  ///
  /// The window is fixed, measured from the accepted pattern.
  static bool inDebounce(
    DateTime? lastAcceptedAt,
    DateTime now, {
    Duration window = captureDebounce,
  }) => lastAcceptedAt != null && now.difference(lastAcceptedAt) < window;
}
