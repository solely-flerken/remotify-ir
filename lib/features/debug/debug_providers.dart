import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/hardware/ir_blaster_provider.dart';
import 'package:remotify_ir/features/hardware/receiver_provider.dart';

class PatternLog {
  const PatternLog({this.count = 0, this.recent = const []});

  final int count;

  /// Newest first.
  final List<IrPattern> recent;

  IrPattern? get last => recent.isEmpty ? null : recent.first;
}

const _maxRecent = 10;

class PatternLogNotifier extends Notifier<PatternLog> {
  @override
  PatternLog build() {
    final sub = ref.watch(receiverProvider).patterns.listen(_add);
    ref.onDispose(sub.cancel);
    return const PatternLog();
  }

  void _add(IrPattern p) {
    state = PatternLog(
      count: state.count + 1,
      recent: [p, ...state.recent].take(_maxRecent).toList(),
    );
  }
}

final patternLogProvider = NotifierProvider<PatternLogNotifier, PatternLog>(
  PatternLogNotifier.new,
);

final irBlasterInfoProvider =
    FutureProvider<({bool hasEmitter, List<(int, int)> ranges})>((ref) async {
      final blaster = ref.watch(irBlasterProvider);
      final hasEmitter = await blaster.hasIrEmitter();
      final ranges = hasEmitter
          ? await blaster.carrierFrequencies()
          : const <(int, int)>[];
      return (hasEmitter: hasEmitter, ranges: ranges);
    }, retry: (_, _) => null);

final fakeLastSentProvider = StreamProvider<IrPattern>(
  (ref) => ref.watch(fakeIrBlasterProvider).sent,
);
