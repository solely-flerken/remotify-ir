import 'dart:ui' show Offset;

import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_spec.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';

/// A snapped drop footprint and whether it is free of overlaps.
typedef Placement = ({CellBox box, bool valid});

CellBox _boxOf(Component c) => (x: c.x, y: c.y, w: c.w, h: c.h);

/// Snaps a new [type] footprint centred at [gridPx] onto the grid.
Placement placementAt(List<Component> cs, ComponentType type, Offset gridPx) {
  final spec = ComponentSpec.of(type);
  final w = spec.defaultW;
  final h = spec.defaultH;
  final boxes = cs.map(_boxOf).toList();
  final b = GridMath.gridBounds(boxes, columns: gridColumns);
  final x = GridMath.snapOrigin(gridPx.dx, w).clamp(0, gridColumns - w);
  final y = GridMath.snapOrigin(gridPx.dy, h).clamp(b.top, b.bottom - 1);
  final box = (x: x, y: y, w: w, h: h);
  return (box: box, valid: !boxes.any((o) => GridMath.overlaps(box, o)));
}

/// Shifts all components so the topmost row is 0.
List<Component> normalizeY(List<Component> cs) {
  if (cs.isEmpty) return cs;
  var minY = cs.first.y;
  for (final c in cs) {
    if (c.y < minY) minY = c.y;
  }
  if (minY == 0) return cs;
  return [for (final c in cs) c.copyWith(y: c.y - minY)];
}

/// Appends a new [type] component at [box], then normalises rows.
List<Component> addAt(List<Component> cs, ComponentType type, CellBox box) =>
    normalizeY([...cs, Component.create(type, x: box.x, y: box.y)]);

/// Removes the component with [id], then normalises rows.
List<Component> removeById(List<Component> cs, String id) => normalizeY([
  for (final c in cs)
    if (c.id != id) c,
]);
