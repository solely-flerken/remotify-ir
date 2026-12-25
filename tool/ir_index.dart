import 'dart:convert';

import 'package:remotify_ir/features/irdb/domain/ir_code.dart';

typedef DeviceName = ({String type, String brand, String model});

typedef Device = ({DeviceName name, int set});

/// Devices and their code sets, with identical code sets stored once.
class IrIndex {
  final List<CodeSet> codeSets = [];

  final List<Device> devices = [];

  final Map<String, int> _setByJson = {};

  void addDevice(DeviceName name, CodeSet codes) {
    final set = _setByJson.putIfAbsent(jsonEncode(codes), () {
      codeSets.add(codes);
      return codeSets.length - 1;
    });
    devices.add((name: name, set: set));
  }
}
