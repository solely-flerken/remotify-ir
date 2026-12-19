import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/features/hardware/data/fake_ir_blaster.dart';
import 'package:remotify_ir/features/hardware/data/method_channel_ir_blaster.dart';
import 'package:remotify_ir/features/hardware/domain/ir_blaster.dart';

final fakeIrBlasterProvider = Provider<FakeIrBlaster>((ref) {
  final b = FakeIrBlaster();
  ref.onDispose(b.dispose);
  return b;
});

final irBlasterProvider = Provider<IrBlaster>(
  (ref) => fakeHardware
      ? ref.watch(fakeIrBlasterProvider)
      : MethodChannelIrBlaster(),
);

final irEmitterAvailableProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(irBlasterProvider).hasIrEmitter(),
);
