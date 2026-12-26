import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/irdb/domain/ir_code.dart';
import 'package:remotify_ir/features/irdb/domain/ir_encoder.dart';
import 'package:remotify_ir/features/irdb/domain/ir_name_labels.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

/// The signal [codeSet] has for each of [remote]'s buttons it names, by
/// button id, whether the button has a signal already or not. The bundled
/// database only has codes [encodeIrCode] can encode; any other is skipped.
Map<String, IrPattern> signalsFor(Remote remote, CodeSet codeSet) => {
  for (final MapEntry(key: id, value: code) in _codesFor(
    remote.allButtons.toList(),
    codeSet,
  ).entries)
    id: ?encodeIrCode(code),
};

/// How many of [remote]'s buttons [codeSet] names: the length of
/// [signalsFor], without encoding a signal for each.
int namedButtonCount(Remote remote, CodeSet codeSet) =>
    _codesFor(remote.allButtons.toList(), codeSet).length;

/// The code for each of [buttons] that [codeSet] names, by button id. The
/// first name matching a button wins; a button without a label is matched by
/// its printed text. A name's fallback label counts only when [buttons], all
/// of a remote's, lack its primary label and no name has it as primary.
Map<String, IrCode> _codesFor(List<RemoteButton> buttons, CodeSet codeSet) {
  final labels = {for (final button in buttons) button.label};
  final byLabel = <Label, IrCode>{};
  final byFallback = <Label, IrCode>{};
  final byName = <String, IrCode>{};
  for (final [name as String, code as IrCode] in codeSet) {
    final normalised = normaliseIrName(name);
    byName.putIfAbsent(normalised, () => code);
    final label = labelForNormalisedIrName(normalised);
    if (label != null) {
      byLabel.putIfAbsent(label, () => code);
      if (labels.contains(label)) continue;
    }
    if (fallbackLabelForNormalisedIrName(normalised) case final fallback?) {
      byFallback.putIfAbsent(fallback, () => code);
    }
  }
  // A primary label wins over the same label as a fallback.
  final byAnyLabel = {...byFallback, ...byLabel};
  // Names of separators only normalise to nothing and match nothing.
  byName.remove('');
  return {
    for (final button in buttons)
      button.id: ?switch (button.displayText) {
        final text? => byName[normaliseIrName(text)],
        null => byAnyLabel[button.label],
      },
  };
}
