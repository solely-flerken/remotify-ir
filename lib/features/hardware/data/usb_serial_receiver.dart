import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/hardware/data/receiver_line_parser.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';
import 'package:usb_serial/usb_serial.dart';

/// USB vendor IDs of common serial chips and boards, tried first.
const _preferredVendorIds = {0x10C4, 0x1A86, 0x0403, 0x303A, 0x2341};

class UsbSerialReceiver implements Receiver {
  final _stateController =
      StreamController<ReceiverConnectionState>.broadcast();
  final _patternController = StreamController<IrPattern>.broadcast();

  UsbPort? _port;
  UsbDevice? _device;
  StreamSubscription<UsbEvent>? _eventSub;
  StreamSubscription<String>? _lineSub;
  Future<void>? _connecting;

  ReceiverConnectionState _state = ReceiverConnectionState.disconnected;
  ReceiverHello? _hello;
  ReceiverException? _lastError;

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

  /// Starts listening for USB attach/detach events and connects once.
  void start() {
    _eventSub = UsbSerial.usbEventStream?.listen((event) {
      if (event.event == UsbEvent.ACTION_USB_ATTACHED) {
        if (_state != ReceiverConnectionState.connected &&
            _state != ReceiverConnectionState.connecting) {
          connect();
        }
      } else if (event.event == UsbEvent.ACTION_USB_DETACHED &&
          event.device == _device) {
        _teardown(ReceiverConnectionState.disconnected);
      }
    });
    connect();
  }

  @override
  Future<void> connect() =>
      _connecting ??= _doConnect().whenComplete(() => _connecting = null);

  Future<void> _doConnect() async {
    final List<UsbDevice> devices;
    try {
      devices = await UsbSerial.listDevices();
    } catch (e) {
      _log('listDevices failed: $e');
      await _teardown(
        ReceiverConnectionState.error,
        ReceiverException(ReceiverError.unknown, '$e'),
      );
      return;
    }
    if (devices.isEmpty) {
      _setState(ReceiverConnectionState.disconnected);
      return;
    }

    devices.sort((a, b) {
      final pa = _preferredVendorIds.contains(a.vid) ? 0 : 1;
      final pb = _preferredVendorIds.contains(b.vid) ? 0 : 1;
      return pa.compareTo(pb);
    });
    _lastError = null;
    _setState(ReceiverConnectionState.connecting);

    String? failure;
    for (final d in devices) {
      final UsbPort? port;
      try {
        port = await d.create();
      } on PlatformException catch (e) {
        failure = e.message ?? e.code;
        _log('create failed: $failure');
        continue;
      }
      if (port == null) continue;

      if (!await port.open()) {
        await port.close();
        failure = 'open failed';
        continue;
      }

      try {
        await port.setPortParameters(
          115200,
          UsbPort.DATABITS_8,
          UsbPort.STOPBITS_1,
          UsbPort.PARITY_NONE,
        );
        await port.setFlowControl(UsbPort.FLOW_CONTROL_OFF);
        // DTR then RTS keeps ESP32 EN/IO0 high so the board doesn't reset into
        // the bootloader; native CDC boards need DTR to start sending.
        await port.setDTR(true);
        await port.setRTS(true);
      } on PlatformException catch (e) {
        failure = e.message ?? e.code;
        _log('configure failed: $failure');
        await port.close();
        continue;
      }

      // Not Transaction.terminated: it caps lines at 1024 bytes.
      _lineSub = const LineSplitter()
          .bind(const Utf8Decoder(allowMalformed: true).bind(port.inputStream!))
          .listen(
            _onLine,
            onError: (Object e) => _teardown(
              ReceiverConnectionState.error,
              ReceiverException(ReceiverError.streamError, '$e'),
            ),
            onDone: () => _teardown(ReceiverConnectionState.disconnected),
          );
      _port = port;
      _device = d;
      _setState(ReceiverConnectionState.connected);
      return;
    }

    final lower = failure?.toLowerCase() ?? '';
    final error = lower.contains('permission')
        ? ReceiverError.permissionDenied
        : (failure?.contains('Not an Serial') ?? false)
        ? ReceiverError.notSerialDevice
        : ReceiverError.openFailed;
    _lastError = ReceiverException(error, failure);
    _setState(ReceiverConnectionState.error);
  }

  void _onLine(String line) {
    switch (parseReceiverLine(line)) {
      case Ok(:final value):
        switch (value) {
          case PatternLine(:final pattern):
            _patternController.add(pattern);
          case HelloLine(:final hello):
            _hello = hello;
        }
      case Err(:final message):
        _log('ignored line: $message');
    }
  }

  Future<void> _teardown(
    ReceiverConnectionState state, [
    ReceiverException? err,
  ]) async {
    final sub = _lineSub;
    final port = _port;
    _lineSub = null;
    _port = null;
    _device = null;
    _hello = null;
    _lastError = err;
    await sub?.cancel();
    try {
      await port?.close();
    } catch (e) {
      _log('close failed: $e');
    }
    _setState(state);
  }

  void _setState(ReceiverConnectionState next) {
    if (_state == next) return;
    _state = next;
    if (!_stateController.isClosed) _stateController.add(next);
  }

  void _log(String m) {
    if (kDebugMode) debugPrint('Receiver: $m');
  }

  @override
  Future<void> disconnect() => _teardown(ReceiverConnectionState.disconnected);

  @override
  Future<void> dispose() async {
    await _eventSub?.cancel();
    _eventSub = null;
    await _teardown(ReceiverConnectionState.disconnected);
    await _stateController.close();
    await _patternController.close();
  }
}
