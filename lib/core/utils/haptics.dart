import 'dart:async';

import 'package:flutter/services.dart';

/// The app's haptic vocabulary: one feel per meaning, so the same outcome
/// feels the same on every screen. Fire-and-forget; never awaited.
abstract final class Haptics {
  /// A press that did something: one light pulse.
  static void success() => unawaited(HapticFeedback.lightImpact());

  /// A press that did nothing: two strong pulses, distinct from [success].
  static void failure() => unawaited(_doublePulse());

  static Future<void> _doublePulse() async {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await HapticFeedback.heavyImpact();
  }
}
