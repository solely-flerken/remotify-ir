import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/hardware/data/usb_serial_receiver.dart';
import 'package:remotify_ir/features/hardware/domain/receiver.dart';

final receiverProvider = Provider<Receiver>((ref) {
  final r = UsbSerialReceiver()..start();
  ref.onDispose(r.dispose);
  return r;
});

final receiverStateProvider = StreamProvider<ReceiverConnectionState>((
  ref,
) async* {
  final r = ref.watch(receiverProvider);
  yield r.state;
  yield* r.stateChanges;
});
