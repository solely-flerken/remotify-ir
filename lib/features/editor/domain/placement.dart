import 'dart:ui' show Offset;

import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_spec.dart';
import 'package:remotify_ir/features/remotes/domain/component_template.dart';

/// A snapped drop footprint and whether it is free of overlaps.
typedef Placement = ({CellBox box, bool valid});

CellBox _boxOf(Component c) => (x: c.x, y: c.y, w: c.w, h: c.h);

/// Snaps a new [t] footprint centred at [gridPx] onto the field.
Placement placementAt(List<Component> cs, ComponentTemplate t, Offset gridPx) {
  final spec = ComponentSpec.of(t.type);
  final w = t.w ?? spec.defaultW;
  final h = t.h ?? spec.defaultH;
  final x = GridMath.snapOrigin(gridPx.dx, w).clamp(0, gridLimit - w);
  final y = GridMath.snapOrigin(gridPx.dy, h).clamp(0, gridLimit - h);
  final box = (x: x, y: y, w: w, h: h);
  return (box: box, valid: !cs.any((o) => GridMath.overlaps(box, _boxOf(o))));
}

/// Snaps the footprint of [moving] with its top-left at [originPx] onto the
/// field. Overlap is checked against every other component.
Placement movePlacementAt(
  List<Component> cs,
  Component moving,
  Offset originPx,
) {
  final cx = originPx.dx + GridMath.spanToPx(moving.w) / 2;
  final cy = originPx.dy + GridMath.spanToPx(moving.h) / 2;
  final x = GridMath.snapOrigin(cx, moving.w).clamp(0, gridLimit - moving.w);
  final y = GridMath.snapOrigin(cy, moving.h).clamp(0, gridLimit - moving.h);
  final box = (x: x, y: y, w: moving.w, h: moving.h);
  return (
    box: box,
    valid: !cs.any(
      (o) => o.id != moving.id && GridMath.overlaps(box, _boxOf(o)),
    ),
  );
}

/// Moves the component with [id] to [box].
List<Component> moveTo(List<Component> cs, String id, CellBox box) => [
  for (final c in cs) c.id == id ? c.copyWith(x: box.x, y: box.y) : c,
];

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

/// Shifts all components so the leftmost column and topmost row are 0.
List<Component> normalizeOrigin(List<Component> cs) {
  final e = GridMath.extent(cs.map(_boxOf));
  if (e == null || (e.left == 0 && e.top == 0)) return cs;
  return [for (final c in cs) c.copyWith(x: c.x - e.left, y: c.y - e.top)];
}

/// Shifts all components so their extent is centred in the field.
List<Component> centerInField(List<Component> cs) {
  final n = normalizeOrigin(cs);
  final e = GridMath.extent(n.map(_boxOf));
  if (e == null) return n;
  final dx = (gridLimit - e.right) ~/ 2;
  final dy = (gridLimit - e.bottom) ~/ 2;
  return [for (final c in n) c.copyWith(x: c.x + dx, y: c.y + dy)];
}

/// Appends a new component from [t] at [box].
List<Component> addAt(List<Component> cs, ComponentTemplate t, CellBox box) => [
  ...cs,
  Component.create(
    t.type,
    x: box.x,
    y: box.y,
    w: t.w,
    h: t.h,
    labels: t.labels,
  ),
];

/// Removes the component with [id].
List<Component> removeById(List<Component> cs, String id) => [
  for (final c in cs)
    if (c.id != id) c,
];
