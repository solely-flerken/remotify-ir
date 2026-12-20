import 'dart:math' as math;

import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/utils/button_order.dart';
import 'package:remotify_ir/core/utils/grid_math.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/editor/domain/placement.dart'
    show normalizeY;
import 'package:remotify_ir/features/generation/domain/generated_remote.dart';
import 'package:remotify_ir/features/generation/domain/generation_failure.dart';
import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_spec.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

/// Turns the model's raw components into valid [Component]s with fresh ids.
/// Nothing the model returns is trusted as is:
/// - w is clamped to [minW, columns], h raised to at least minH; a
///   single-button type is held to at most 2x1. Then x is
///   clamped so the component lies inside the columns. A type whose minimum
///   width exceeds [columns] can't be placed and is dropped.
/// - Overlaps are resolved by pushing later components (reading order: y,
///   then x, then input order) down until they overlap nothing placed before.
/// - Labels are padded with [Label.none] or truncated to the slot count.
/// - Texts and colours are padded with null or truncated to the slot count;
///   a text is kept only on a [Label.none] button and cut to
///   [maxButtonTextLength].
/// - Columns no component touches are removed and runs of empty rows shrink
///   to one (the model tends to spread buttons out with gaps).
/// - Rows are shifted so the topmost row is 0.
///
/// Returns [GenerationFailure.emptyResult] if no component survives.
Result<List<Component>> postProcessComponents(
  List<GeneratedComponent> generated, {
  int columns = gridColumns,
}) {
  final fitted = [
    for (final g in generated)
      if (_fit(g, columns) case final box?) (source: g, box: box),
  ];
  final ordered = sortByReadingOrder(
    fitted,
    x: (f) => f.box.x,
    y: (f) => f.box.y,
  );
  final placed = <CellBox>[];
  final components = <Component>[];
  for (final f in ordered) {
    final box = _pushDown(f.box, placed);
    placed.add(box);
    components.add(
      Component.create(
        f.source.type,
        x: box.x,
        y: box.y,
        w: box.w,
        h: box.h,
        shape: f.source.shape,
        labels: _fitLabels(f.source),
        texts: _fitTexts(f.source),
        colors: _fitColors(f.source),
      ),
    );
  }
  if (components.isEmpty) {
    return const Err(
      'no component fits the grid',
      reason: GenerationFailure.emptyResult,
    );
  }
  return Ok(normalizeY(_compact(components)));
}

/// Removes columns no component touches and shrinks runs of empty rows to
/// one, so a layout spread across the grid with gaps between neighbouring
/// buttons becomes tight, while a deliberate gap between groups survives as
/// a single empty row.
List<Component> _compact(List<Component> cs) {
  final usedCols = <int>{};
  final usedRows = <int>{};
  var maxX = 0;
  var maxY = 0;
  for (final c in cs) {
    for (var x = c.x; x < c.x + c.w; x++) {
      usedCols.add(x);
    }
    for (var y = c.y; y < c.y + c.h; y++) {
      usedRows.add(y);
    }
    maxX = math.max(maxX, c.x + c.w);
    maxY = math.max(maxY, c.y + c.h);
  }
  // New index of each old column/row: empty columns vanish; an empty row
  // after another empty row vanishes.
  final colAt = List<int>.filled(maxX + 1, 0);
  for (var x = 0, n = 0; x <= maxX; x++) {
    colAt[x] = n;
    if (usedCols.contains(x)) n++;
  }
  final rowAt = List<int>.filled(maxY + 1, 0);
  for (var y = 0, n = 0; y <= maxY; y++) {
    rowAt[y] = n;
    final empty = !usedRows.contains(y);
    final prevEmpty = y > 0 && !usedRows.contains(y - 1);
    if (!empty || !prevEmpty) n++;
  }
  return [for (final c in cs) c.copyWith(x: colAt[c.x], y: rowAt[c.y])];
}

/// Clamped footprint of [g], or null if its type can't fit [columns].
CellBox? _fit(GeneratedComponent g, int columns) {
  final spec = ComponentSpec.of(g.type);
  if (spec.minW > columns) return null;
  // A lone button is at most 2x1, so the model can't blow buttons up to fill
  // the width (sizes then stay consistent across remotes).
  final lone = spec.buttonCount == 1;
  final w = g.w.clamp(spec.minW, lone ? math.min(2, columns) : columns).toInt();
  final h = lone ? spec.minH : math.max(g.h, spec.minH);
  final x = g.x.clamp(0, columns - w);
  return (x: x, y: g.y, w: w, h: h);
}

/// Moves [box] down until it overlaps none of [placed]. Each step jumps to
/// the lowest bottom edge among the boxes it currently overlaps, so y
/// strictly increases and the loop ends.
CellBox _pushDown(CellBox box, List<CellBox> placed) {
  var b = box;
  while (true) {
    var bottom = b.y;
    for (final p in placed) {
      if (GridMath.overlaps(b, p) && p.y + p.h > bottom) bottom = p.y + p.h;
    }
    if (bottom == b.y) return b;
    b = (x: b.x, y: bottom, w: b.w, h: b.h);
  }
}

/// Labels in slot order: extra ones dropped, missing ones [Label.none].
List<Label> _fitLabels(GeneratedComponent g) {
  final count = ComponentSpec.of(g.type).buttonCount;
  return [
    for (var i = 0; i < count; i++)
      i < g.labels.length ? g.labels[i] : Label.none,
  ];
}

/// Texts in slot order: only on [Label.none] buttons, cut to the max length.
List<String?> _fitTexts(GeneratedComponent g) {
  final labels = _fitLabels(g);
  return [
    for (var i = 0; i < labels.length; i++)
      if (labels[i] != Label.none || i >= g.texts.length || g.texts[i] == null)
        null
      else
        g.texts[i]!.length > maxButtonTextLength
            ? g.texts[i]!.substring(0, maxButtonTextLength)
            : g.texts[i],
  ];
}

/// Colours in slot order: extra ones dropped, missing ones null. None on a
/// colour row, whose keys already show their colour.
List<ButtonColor?> _fitColors(GeneratedComponent g) {
  final count = ComponentSpec.of(g.type).buttonCount;
  if (g.type == ComponentType.colorRow) return List.filled(count, null);
  return [
    for (var i = 0; i < count; i++) i < g.colors.length ? g.colors[i] : null,
  ];
}
