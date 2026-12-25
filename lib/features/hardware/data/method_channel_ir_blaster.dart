import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'package:remotify_ir/features/hardware/domain/ir_blaster.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';

class MethodChannelIrBlaster implements IrBlaster {
  MethodChannelIrBlaster([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel('remotify_ir/ir_blaster');

  final MethodChannel _channel;

  @override
  Future<bool> hasIrEmitter() async {
    try {
      return await _channel.invokeMethod<bool>('hasIrEmitter') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> transmit(IrPattern pattern, {bool toggle = false}) async {
    try {
      await _channel.invokeMethod<void>('transmit', {
        'carrierHz': pattern.carrierHz,
        'pattern': Int32List.fromList(pattern.pulsesFor(toggle: toggle)),
      });
    } on MissingPluginException {
      throw const IrBlasterException(IrBlasterError.noEmitter);
    } on PlatformException catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<List<(int min, int max)>> carrierFrequencies() async {
    try {
      final ranges = await _channel.invokeListMethod<List<Object?>>(
        'getCarrierFrequencies',
      );
      if (ranges == null) return [];
      return [for (final r in ranges) (r[0]! as int, r[1]! as int)];
    } on MissingPluginException {
      throw const IrBlasterException(IrBlasterError.noEmitter);
    } on PlatformException catch (e) {
      throw _map(e);
    }
  }

  IrBlasterException _map(PlatformException e) {
    final error = switch (e.code) {
      'NO_IR_EMITTER' => IrBlasterError.noEmitter,
      'INVALID_ARGUMENT' => IrBlasterError.invalidArgument,
      'PERMISSION_DENIED' => IrBlasterError.permissionDenied,
      'TRANSMIT_FAILED' => IrBlasterError.transmitFailed,
      _ => IrBlasterError.unknown,
    };
    return IrBlasterException(error, e.message);
  }
}
