import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

/// What a RemoteGenerator read from a photo, before post-processing.
///
/// Not yet valid for a Remote: positions may lie outside the grid, sizes may
/// be below the spec minimums, components may overlap, and label counts may
/// not match the slot count.
class GeneratedRemote {
  GeneratedRemote({
    required this.name,
    required List<GeneratedComponent> components,
    this.brand,
    this.model,
    this.deviceType,
  }) : components = List.unmodifiable(components);

  /// Suggested name, trimmed; empty when the model gave none.
  final String name;

  /// As printed on the remote, trimmed; null when none was read.
  final String? brand;
  final String? model;

  /// One of deviceTypes; null when unclear.
  final String? deviceType;
  final List<GeneratedComponent> components;

  @override
  String toString() =>
      'GeneratedRemote(name: $name, brand: $brand, model: $model, '
      'deviceType: $deviceType, components: ${components.length})';
}

/// One component as the model described it, in grid cells.
class GeneratedComponent {
  GeneratedComponent({
    required this.type,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.shape,
    required List<Label> labels,
    List<String?> texts = const [],
    List<ButtonColor?> colors = const [],
  }) : labels = List.unmodifiable(labels),
       texts = List.unmodifiable(texts),
       colors = List.unmodifiable(colors);

  final ComponentType type;
  final int x;
  final int y;
  final int w;
  final int h;
  final ButtonShape shape;

  /// In the type's slot order; length not yet checked against the spec.
  final List<Label> labels;

  /// Printed button texts and fill colours (null = none), in slot order;
  /// lengths not yet checked either.
  final List<String?> texts;
  final List<ButtonColor?> colors;

  @override
  String toString() =>
      'GeneratedComponent($type at $x,$y size ${w}x$h, ${labels.length} labels)';
}
