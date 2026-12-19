import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

/// A single button of a component, optionally mapped to a captured IR pattern.
class RemoteButton {
  const RemoteButton({
    required this.id,
    required this.slot,
    this.label = Label.none,
    this.pattern,
  });

  final String id;
  final String slot;
  final Label label;
  final IrPattern? pattern;

  bool get isMapped => pattern != null;

  /// [clearPattern] wins over [pattern].
  RemoteButton copyWith({
    Label? label,
    IrPattern? pattern,
    bool clearPattern = false,
  }) {
    return RemoteButton(
      id: id,
      slot: slot,
      label: label ?? this.label,
      pattern: clearPattern ? null : (pattern ?? this.pattern),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RemoteButton &&
        other.id == id &&
        other.slot == slot &&
        other.label == label &&
        other.pattern == pattern;
  }

  @override
  int get hashCode => Object.hash(id, slot, label, pattern);

  @override
  String toString() =>
      'RemoteButton(id: $id, slot: $slot, label: $label, mapped: $isMapped)';
}
