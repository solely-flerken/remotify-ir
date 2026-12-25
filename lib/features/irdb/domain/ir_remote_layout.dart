import 'package:remotify_ir/features/irdb/domain/ir_code.dart';
import 'package:remotify_ir/features/irdb/domain/ir_database.dart';
import 'package:remotify_ir/features/irdb/domain/ir_encoder.dart';
import 'package:remotify_ir/features/irdb/domain/ir_name_labels.dart';
import 'package:remotify_ir/features/irdb/domain/ir_names.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

const _columns = 3;

/// One mapped button per code of [codeSet], in its order, [_columns] to a
/// row. A button shows the label its name maps to, else the name itself. A
/// code that can't be encoded gets no button.
List<Component> gridComponentsFor(CodeSet codeSet) {
  final components = <Component>[];
  for (final [name as String, code as IrCode] in codeSet) {
    final pattern = encodeIrCode(code);
    if (pattern == null) continue;
    final label = labelForIrName(name) ?? Label.none;
    final i = components.length;
    final component = Component.create(
      ComponentType.single,
      x: i % _columns,
      y: i ~/ _columns,
      labels: [label],
      texts: [
        if (label == Label.none) fitButtonText(irDisplayName(name)) else null,
      ],
    );
    components.add(
      component.copyWith(
        buttons: [component.buttons.single.copyWith(pattern: pattern)],
      ),
    );
  }
  return components;
}

/// A new, unsaved remote for [device], laid out by [gridComponentsFor].
Remote remoteForDevice(IrDatabase database, IrDevice device) => Remote.create(
  name: deviceName(device),
  components: gridComponentsFor(database.codeSets[device.set]),
  brand: irDisplayName(device.brand),
  model: modelName(device),
  deviceType: device.type,
);
