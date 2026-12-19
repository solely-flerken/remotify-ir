import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/hardware/data/nec_frame.dart';
import 'package:remotify_ir/features/hardware/data/receiver_line_parser.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';

/// Simulated Receiver for running without hardware.
class FakeReceiver implements Receiver {
  FakeReceiver({
    this.connectDelay = const Duration(milliseconds: 600),
    bool plugged = true,
    Random? random,
  }) : _random = random ?? Random() {
    _plugged = plugged;
  }

  final Duration connectDelay;
  final Random _random;

  final _stateController =
      StreamController<ReceiverConnectionState>.broadcast();
  final _patternController = StreamController<IrPattern>.broadcast();

  Future<void>? _connecting;
  bool _plugged = true;
  bool _disposed = false;

  ReceiverConnectionState _state = ReceiverConnectionState.disconnected;
  ReceiverHello? _hello;
  ReceiverException? _lastError;

  bool get plugged => _plugged;

  @override
  ReceiverConnectionState get state => _state;

  @override
  Stream<ReceiverConnectionState> get stateChanges => _stateController.stream;

  @override
  Stream<IrPattern> get patterns => _patternController.stream;

  @override
  ReceiverHello? get hello => _hello;

  @override
  ReceiverException? get lastError => _lastError;

  /// Connects once if the fake device is plugged in.
  void start() {
    if (_plugged) connect();
  }

  @override
  Future<void> connect() =>
      _connecting ??= _doConnect().whenComplete(() => _connecting = null);

  Future<void> _doConnect() async {
    if (!_plugged) {
      _setState(ReceiverConnectionState.disconnected);
      return;
    }
    _lastError = null;
    _setState(ReceiverConnectionState.connecting);
    await Future<void>.delayed(connectDelay);
    if (_disposed || !_plugged) return;
    _feed('{"v":1,"hello":"fake-receiver","fw":"0.0.0-fake"}');
    _setState(ReceiverConnectionState.connected);
  }

  @override
  Future<void> disconnect() async {
    _hello = null;
    _lastError = null;
    _setState(ReceiverConnectionState.disconnected);
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _stateController.close();
    await _patternController.close();
  }

  /// Simulates plugging the Receiver in.
  void plug() {
    _plugged = true;
    connect();
  }

  /// Simulates pulling the Receiver out.
  void unplug() {
    _plugged = false;
    _hello = null;
    _setState(ReceiverConnectionState.disconnected);
  }

  void simulateError([ReceiverError error = ReceiverError.permissionDenied]) {
    _lastError = ReceiverException(error, 'Simulated');
    _setState(ReceiverConnectionState.error);
  }

  /// Emits one NEC frame for [code]. False if not connected.
  bool simulatePress(int code) {
    if (_state != ReceiverConnectionState.connected) return false;
    _feedPulses(necFrame(code, random: _random));
    return true;
  }

  /// Emits [pulses] again with ±5 % timing jitter, as a second press of the
  /// same physical button would. False if not connected.
  bool simulatePattern(List<int> pulses) {
    if (_state != ReceiverConnectionState.connected) return false;
    _feedPulses([
      for (final p in pulses)
        (p * (1 + (_random.nextDouble() * 2 - 1) * 0.05)).round(),
    ]);
    return true;
  }

  /// Emits one NEC repeat frame. False if not connected.
  bool simulateRepeat() {
    if (_state != ReceiverConnectionState.connected) return false;
    _feedPulses(necRepeatFrame(random: _random));
    return true;
  }

  /// Emits [count] full frames of [code] spaced by [interval].
  Future<bool> simulateBurst(
    int code, {
    int count = 3,
    Duration interval = const Duration(milliseconds: 110),
  }) async {
    if (_state != ReceiverConnectionState.connected) return false;
    for (var i = 0; i < count; i++) {
      if (i > 0) await Future<void>.delayed(interval);
      if (_disposed || !simulatePress(code)) return false;
    }
    return true;
  }

  void _feedPulses(List<int> pulses) =>
      _feed(jsonEncode({'v': 1, 'pulses': pulses}));

  void _feed(String line) {
    switch (parseReceiverLine(line)) {
      case Ok(:final value):
        switch (value) {
          case PatternLine(:final pattern):
            if (!_patternController.isClosed) _patternController.add(pattern);
          case HelloLine(:final hello):
            _hello = hello;
        }
      case Err(:final message):
        _log('ignored line: $message');
    }
  }

  void _setState(ReceiverConnectionState next) {
    if (_state == next) return;
    _state = next;
    if (!_stateController.isClosed) _stateController.add(next);
  }

  void _log(String m) {
    if (kDebugMode) debugPrint('FakeReceiver: $m');
  }
}
