import 'package:remotify_ir/core/utils/uuid.dart';
import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/component_spec.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

/// A placed component on a remote's grid, owning its buttons.
class Component {
  Component({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.shape,
    required List<RemoteButton> buttons,
  }) : buttons = List.unmodifiable(buttons),
       assert(
         buttons.length == ComponentSpec.of(type).buttonCount,
         'Button count must match the component spec',
       ),
       assert(
         _slotsMatch(type, buttons),
         'Button slots must match the component spec order',
       ),
       assert(w >= 1 && h >= 1, 'Size must be at least 1x1');

  /// Creates a component of [type] with fresh ids, filling unspecified values
  /// from its [ComponentSpec].
  factory Component.create(
    ComponentType type, {
    required int x,
    required int y,
    int? w,
    int? h,
    ButtonShape? shape,
    List<Label>? labels,
    List<String?>? texts,
    List<ButtonColor?>? colors,
  }) {
    final spec = ComponentSpec.of(type);
    assert(
      labels == null || labels.length == spec.buttonCount,
      'Labels length must match the component spec',
    );
    assert(
      texts == null || texts.length == spec.buttonCount,
      'Texts length must match the component spec',
    );
    assert(
      colors == null || colors.length == spec.buttonCount,
      'Colors length must match the component spec',
    );
    return Component(
      id: newId(),
      type: type,
      x: x,
      y: y,
      w: w ?? spec.defaultW,
      h: h ?? spec.defaultH,
      shape: shape ?? spec.defaultShape,
      buttons: [
        for (var i = 0; i < spec.buttonCount; i++)
          RemoteButton(
            id: newId(),
            slot: spec.slots[i],
            label: labels?[i] ?? spec.defaultLabels[i],
            text: texts?[i],
            color: colors?[i],
          ),
      ],
    );
  }

  final String id;
  final ComponentType type;
  final int x;
  final int y;
  final int w;
  final int h;
  final ButtonShape shape;
  final List<RemoteButton> buttons;

  ComponentSpec get spec => ComponentSpec.of(type);

  Component copyWith({
    int? x,
    int? y,
    int? w,
    int? h,
    ButtonShape? shape,
    List<RemoteButton>? buttons,
  }) {
    return Component(
      id: id,
      type: type,
      x: x ?? this.x,
      y: y ?? this.y,
      w: w ?? this.w,
      h: h ?? this.h,
      shape: shape ?? this.shape,
      buttons: buttons ?? this.buttons,
    );
  }

  static bool _slotsMatch(ComponentType type, List<RemoteButton> buttons) {
    final slots = ComponentSpec.of(type).slots;
    if (slots.length != buttons.length) return false;
    for (var i = 0; i < slots.length; i++) {
      if (slots[i] != buttons[i].slot) return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Component &&
        other.id == id &&
        other.type == type &&
        other.x == x &&
        other.y == y &&
        other.w == w &&
        other.h == h &&
        other.shape == shape &&
        _listEquals(other.buttons, buttons);
  }

  @override
  int get hashCode =>
      Object.hash(id, type, x, y, w, h, shape, Object.hashAll(buttons));

  @override
  String toString() =>
      'Component(id: $id, type: $type, at: $x,$y, size: ${w}x$h)';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
