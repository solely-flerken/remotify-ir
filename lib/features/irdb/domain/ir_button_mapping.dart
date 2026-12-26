import 'package:remotify_ir/features/irdb/domain/ir_code.dart';
import 'package:remotify_ir/features/irdb/domain/ir_encoder.dart';
import 'package:remotify_ir/features/irdb/domain/ir_name_labels.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

/// The code [codeSet] has for each of [remote]'s buttons without a signal.
Map<RemoteButton, IrCode> fillsFor(Remote remote, CodeSet codeSet) => {
  for (final MapEntry(key: button, value: code) in _codesFor(
    remote.allButtons,
    codeSet,
  ).entries)
    if (!button.isMapped) button: code,
};

/// [remote] with each button of [fills] given its code's signal. The bundled
/// database only has codes [encodeIrCode] can encode; any other is skipped.
Remote applyFills(Remote remote, Map<RemoteButton, IrCode> fills) {
  var result = remote;
  for (final MapEntry(key: button, value: code) in fills.entries) {
    if (encodeIrCode(code) case final pattern?) {
      result = result.replaceButton(button.copyWith(pattern: pattern));
    }
  }
  return result;
}

/// The code for each of [buttons] that [codeSet] names. The first name
/// matching a button wins; a button without a label is matched by its printed
/// text. A name's fallback label counts only when [buttons], all of a
/// remote's, lack its primary label and no name has it as primary.
Map<RemoteButton, IrCode> _codesFor(
  Iterable<RemoteButton> buttons,
  CodeSet codeSet,
) {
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
      button: ?switch (button.displayText) {
        final text? => byName[normaliseIrName(text)],
        null => byAnyLabel[button.label],
      },
  };
}
