import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

/// Longest text a button can carry.
const int maxButtonTextLength = 8;

/// [text] trimmed and cut to [maxButtonTextLength]; null when blank.
String? fitButtonText(String? text) {
  final trimmed = text?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  return trimmed.length > maxButtonTextLength
      ? trimmed.substring(0, maxButtonTextLength).trimRight()
      : trimmed;
}

/// A single button of a component, optionally mapped to a captured IR pattern.
class RemoteButton {
  const RemoteButton({
    required this.id,
    required this.slot,
    this.label = Label.none,
    this.pattern,
    this.text,
    this.color,
  });

  final String id;
  final String slot;
  final Label label;
  final IrPattern? pattern;

  /// Short text printed on the button, shown when [label] is [Label.none]; at
  /// most [maxButtonTextLength] characters.
  final String? text;

  /// Fill colour; null is the component's normal fill.
  final ButtonColor? color;

  bool get isMapped => pattern != null;

  /// The [text] to print, or null where [label] is shown instead.
  String? get displayText => label == Label.none ? text : null;

  /// [clearPattern], [clearText] and [clearColor] win over their values.
  RemoteButton copyWith({
    Label? label,
    IrPattern? pattern,
    bool clearPattern = false,
    String? text,
    bool clearText = false,
    ButtonColor? color,
    bool clearColor = false,
  }) {
    return RemoteButton(
      id: id,
      slot: slot,
      label: label ?? this.label,
      pattern: clearPattern ? null : (pattern ?? this.pattern),
      text: clearText ? null : (text ?? this.text),
      color: clearColor ? null : (color ?? this.color),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RemoteButton &&
        other.id == id &&
        other.slot == slot &&
        other.label == label &&
        other.pattern == pattern &&
        other.text == text &&
        other.color == color;
  }

  @override
  int get hashCode => Object.hash(id, slot, label, pattern, text, color);

  @override
  String toString() =>
      'RemoteButton(id: $id, slot: $slot, label: $label, text: $text, color: $color, '
      'mapped: $isMapped)';
}
