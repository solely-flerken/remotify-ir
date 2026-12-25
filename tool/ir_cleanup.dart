import 'package:remotify_ir/features/irdb/domain/ir_code.dart';
import 'package:remotify_ir/features/irdb/domain/ir_encoder.dart';

import 'ir_file_parser.dart';
import 'irdb_files.dart';

// _Converted_: bulk imports of unclear provenance and licence. ACs: codes
// carry the whole AC state, not one button.
const _excludedFolders = {'_Converted_', 'ACs'};

// Hz
const _minFrequency = 30000;
const _maxFrequency = 60000;

/// Longest raw pattern Android will transmit, in microseconds.
const _maxDuration = 2000000;

enum EntryDrop {
  malformed('malformed'),
  unsupportedProtocol('unsupported protocol'),
  frequency('raw: frequency outside $_minFrequency-$_maxFrequency Hz'),
  tooShort('raw: fewer than two durations'),
  zeroDuration('raw: contains a zero duration'),
  tooLong('raw: longer than $_maxDuration us in total'),
  duplicateName('duplicate name');

  const EntryDrop(this.description);

  final String description;
}

enum FileDrop {
  skippedFolder('in an excluded folder'),
  notIr('not an .ir file'),
  misplaced('hidden or outside a category folder'),
  nothingUsable('no usable entries');

  const FileDrop(this.description);

  final String description;
}

class CleanStats {
  final Map<FileDrop, int> droppedFiles = {};

  final Map<EntryDrop, int> droppedEntries = {};

  final Map<String, int> droppedProtocols = {};

  int rewritten = 0;

  int unchanged = 0;
}

FileDrop? pathDrop(List<String> segments) {
  if (segments.length > 1 && _excludedFolders.contains(segments.first)) {
    return FileDrop.skippedFolder;
  }
  if (isCategorisedIrFile(segments)) return null;
  return hasIrExtension(segments.last) ? FileDrop.misplaced : FileDrop.notIr;
}

/// Keeps the first sendable entry of each name, ignoring case. [onDrop] gets
/// every other one, with a null signal if malformed.
List<IrSignal> usableSignals(
  IrFile file, {
  required void Function(EntryDrop reason, IrSignal? signal) onDrop,
}) {
  for (var i = 0; i < file.malformed; i++) {
    onDrop(EntryDrop.malformed, null);
  }
  final usable = <IrSignal>[];
  final names = <String>{};
  for (final signal in file.signals) {
    var drop = _unsendable(signal.code);
    if (drop == null && !names.add(signal.name.toLowerCase())) {
      drop = EntryDrop.duplicateName;
    }
    if (drop == null) {
      usable.add(signal);
    } else {
      onDrop(drop, signal);
    }
  }
  return usable;
}

EntryDrop? _unsendable(IrCode code) {
  if (code.isParsed) {
    return encodableProtocols.contains(code.first)
        ? null
        : EntryDrop.unsupportedProtocol;
  }
  return _unsendableRaw(code.first as int, code.skip(1).cast<int>());
}

EntryDrop? _unsendableRaw(int frequency, Iterable<int> durations) {
  if (frequency < _minFrequency || frequency > _maxFrequency) {
    return EntryDrop.frequency;
  }
  if (durations.length < 2) return EntryDrop.tooShort;
  if (durations.contains(0)) return EntryDrop.zeroDuration;
  final total = durations.fold(0, (sum, duration) => sum + duration);
  return total > _maxDuration ? EntryDrop.tooLong : null;
}
