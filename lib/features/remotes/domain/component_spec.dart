import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

/// Static description of a [ComponentType]: its button slots, default labels
/// and size constraints.
///
/// Sizes are in grid cells; all widths are <= 6 (the grid width).
final class ComponentSpec {
  const ComponentSpec({
    required this.type,
    required this.slots,
    required this.defaultLabels,
    required this.minW,
    required this.minH,
    required this.defaultW,
    required this.defaultH,
    required this.defaultShape,
  });

  final ComponentType type;
  final List<String> slots;
  final List<Label> defaultLabels;
  final int minW;
  final int minH;
  final int defaultW;
  final int defaultH;
  final ButtonShape defaultShape;

  int get buttonCount => slots.length;

  static ComponentSpec of(ComponentType type) => switch (type) {
    ComponentType.single => _single,
    ComponentType.power => _power,
    ComponentType.numberPad => _numberPad,
    ComponentType.dPad => _dPad,
    ComponentType.rocker => _rocker,
    ComponentType.mediaRow => _mediaRow,
    ComponentType.transportRow => _transportRow,
    ComponentType.navRow => _navRow,
    ComponentType.colorRow => _colorRow,
  };

  static const _single = ComponentSpec(
    type: ComponentType.single,
    slots: ['main'],
    defaultLabels: [Label.none],
    minW: 1,
    minH: 1,
    defaultW: 1,
    defaultH: 1,
    defaultShape: ButtonShape.roundedRect,
  );

  static const _power = ComponentSpec(
    type: ComponentType.power,
    slots: ['main'],
    defaultLabels: [Label.power],
    minW: 1,
    minH: 1,
    defaultW: 1,
    defaultH: 1,
    defaultShape: ButtonShape.circle,
  );

  static const _numberPad = ComponentSpec(
    type: ComponentType.numberPad,
    slots: [
      'digit_1',
      'digit_2',
      'digit_3',
      'digit_4',
      'digit_5',
      'digit_6',
      'digit_7',
      'digit_8',
      'digit_9',
      'digit_0',
    ],
    defaultLabels: [
      Label.d1,
      Label.d2,
      Label.d3,
      Label.d4,
      Label.d5,
      Label.d6,
      Label.d7,
      Label.d8,
      Label.d9,
      Label.d0,
    ],
    minW: 3,
    minH: 4,
    defaultW: 6,
    defaultH: 4,
    defaultShape: ButtonShape.roundedRect,
  );

  // Default 4x3, so a d-pad sits level between two 1x3 rockers.
  static const _dPad = ComponentSpec(
    type: ComponentType.dPad,
    slots: ['up', 'left', 'ok', 'right', 'down'],
    defaultLabels: [Label.up, Label.left, Label.ok, Label.right, Label.down],
    minW: 3,
    minH: 3,
    defaultW: 4,
    defaultH: 3,
    defaultShape: ButtonShape.circle,
  );

  static const _rocker = ComponentSpec(
    type: ComponentType.rocker,
    slots: ['plus', 'minus'],
    defaultLabels: [Label.volUp, Label.volDown],
    minW: 1,
    minH: 2,
    defaultW: 1,
    defaultH: 3,
    defaultShape: ButtonShape.pill,
  );

  static const _mediaRow = ComponentSpec(
    type: ComponentType.mediaRow,
    slots: ['rewind', 'play_pause', 'fast_forward'],
    defaultLabels: [Label.rewind, Label.playPause, Label.fastForward],
    minW: 3,
    minH: 1,
    defaultW: 3,
    defaultH: 1,
    defaultShape: ButtonShape.roundedRect,
  );

  static const _transportRow = ComponentSpec(
    type: ComponentType.transportRow,
    slots: ['previous', 'stop', 'record', 'next'],
    defaultLabels: [Label.previous, Label.stop, Label.record, Label.next],
    minW: 4,
    minH: 1,
    defaultW: 4,
    defaultH: 1,
    defaultShape: ButtonShape.roundedRect,
  );

  static const _navRow = ComponentSpec(
    type: ComponentType.navRow,
    slots: ['back', 'home', 'menu'],
    defaultLabels: [Label.back, Label.home, Label.menu],
    minW: 3,
    minH: 1,
    defaultW: 3,
    defaultH: 1,
    defaultShape: ButtonShape.roundedRect,
  );

  static const _colorRow = ComponentSpec(
    type: ComponentType.colorRow,
    slots: ['red', 'green', 'yellow', 'blue'],
    defaultLabels: [Label.red, Label.green, Label.yellow, Label.blue],
    minW: 4,
    minH: 1,
    defaultW: 6,
    defaultH: 1,
    defaultShape: ButtonShape.pill,
  );
}
