import 'package:remotify_ir/features/irdb/domain/ir_code.dart';

/// [type] is one of deviceTypes; [set] indexes [IrDatabase.codeSets].
typedef IrDevice = ({String type, String brand, String model, int set});

/// Known devices and the code sets they answer to; several devices can share
/// one set.
class IrDatabase {
  const IrDatabase({required this.codeSets, required this.devices});

  final List<CodeSet> codeSets;
  final List<IrDevice> devices;
}
