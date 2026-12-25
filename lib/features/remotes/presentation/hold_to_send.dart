import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/features/hardware/domain/ir_blaster.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';

/// Sends a pattern once, then repeats it while held. Like a physical remote,
/// each new press flips the toggle bit and repeats keep it (RC5, RC6).
class HoldToSend {
  HoldToSend(this._blaster, {required this.onError, this.onSent});

  final IrBlaster _blaster;
  final void Function(IrBlasterException) onError;

  /// Called after each successful transmit.
  final VoidCallback? onSent;
  Timer? _timer;
  bool _inFlight = false;
  bool _toggle = false;

  void start(IrPattern p) {
    stop();
    _toggle = !_toggle;
    _send(p);
    _timer = Timer.periodic(irRepeatInterval, (_) => _send(p));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _send(IrPattern p) async {
    if (_inFlight) return; // skip the tick, never queue
    _inFlight = true;
    try {
      await _blaster.transmit(p, toggle: _toggle);
      onSent?.call();
    } on IrBlasterException catch (e) {
      stop();
      onError(e);
    } catch (e) {
      stop();
      if (kDebugMode) debugPrint('transmit failed: $e');
    } finally {
      _inFlight = false;
    }
  }

  void dispose() => stop();
}
