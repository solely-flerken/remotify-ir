import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/utils/list_equals.dart';

/// One IR frame: alternating mark/space durations in microseconds, starting
/// with a mark, sent at [carrierHz].
class IrPattern {
  IrPattern(
    List<int> pulses, {
    this.carrierHz = irCarrierHz,
    List<int>? toggled,
  }) : pulses = List.unmodifiable(pulses),
       toggled = toggled == null ? null : List.unmodifiable(toggled);

  final List<int> pulses;

  final int carrierHz;

  /// The same signal with the protocol's toggle bit flipped (RC5, RC6), which
  /// receivers use to tell a new press from a held one.
  final List<int>? toggled;

  /// What to send for a press: [toggled] when [toggle] is set and the signal
  /// has one.
  List<int> pulsesFor({required bool toggle}) =>
      toggle ? toggled ?? pulses : pulses;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IrPattern &&
          carrierHz == other.carrierHz &&
          listEquals(pulses, other.pulses) &&
          listEquals(toggled, other.toggled);

  @override
  int get hashCode => Object.hash(
    carrierHz,
    Object.hashAll(pulses),
    toggled == null ? null : Object.hashAll(toggled!),
  );

  @override
  String toString() =>
      'IrPattern(length: ${pulses.length}, carrierHz: $carrierHz, '
      'toggled: ${toggled != null}, first: ${pulses.take(4).toList()})';
}
