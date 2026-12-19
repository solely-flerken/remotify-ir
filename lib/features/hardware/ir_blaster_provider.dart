import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:remotify_ir/features/hardware/data/method_channel_ir_blaster.dart';
import 'package:remotify_ir/features/hardware/domain/ir_blaster.dart';

final irBlasterProvider = Provider<IrBlaster>(
  (ref) => MethodChannelIrBlaster(),
);
