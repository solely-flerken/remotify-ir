import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:remotify_ir/core/utils/json_text.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/generation/domain/generated_remote.dart';
import 'package:remotify_ir/features/generation/domain/generation_failure.dart';
import 'package:remotify_ir/features/generation/data/generation_prompt.dart'
    show noButtonColor;
import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_spec.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/device_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';

/// Encodes [components] in the output schema's shape, for the refine prompt.
String encodeLayoutForPrompt(List<Component> components) => jsonEncode({
  'components': [
    for (final c in components)
      {
        'type': c.type.name,
        'x': c.x,
        'y': c.y,
        'w': c.w,
        'h': c.h,
        'shape': c.shape.name,
        'labels': [for (final b in c.buttons) b.label.name],
        'texts': [for (final b in c.buttons) b.text ?? ''],
        'colors': [for (final b in c.buttons) b.color?.name ?? noButtonColor],
      },
  ],
});

void _log(String message) {
  if (kDebugMode) debugPrint('generated_remote_json: $message');
}

/// Decodes the model's output. Repairs values where it can: enums match
/// case-insensitively (casing isn't guaranteed by structured outputs), an
/// unknown type becomes single, an unknown shape the spec default, an
/// unknown label none. Texts and colours are optional: missing, invalid, ""
/// and "default" entries become null. A component without usable
/// coordinates is skipped.
Result<GeneratedRemote> decodeGeneratedRemote(Object? json) {
  if (json is! Map) {
    return const Err(
      'output is not an object',
      reason: GenerationFailure.malformedOutput,
    );
  }
  final rawComponents = json['components'];
  if (rawComponents is! List) {
    return const Err(
      'output has no components list',
      reason: GenerationFailure.malformedOutput,
    );
  }
  final components = <GeneratedComponent>[];
  for (final raw in rawComponents) {
    final c = _decodeComponent(raw);
    if (c == null) {
      _log('skipped component: $raw');
      continue;
    }
    components.add(c);
  }
  if (components.isEmpty) {
    return const Err(
      'no usable components',
      reason: GenerationFailure.emptyResult,
    );
  }
  final name = json['name'];
  return Ok(
    GeneratedRemote(
      name: name is String ? name.trim() : '',
      brand: decodeText(json['brand']),
      model: decodeText(json['model']),
      deviceType: decodeDeviceType(json['deviceType']),
      components: components,
    ),
  );
}

GeneratedComponent? _decodeComponent(Object? raw) {
  if (raw is! Map) return null;
  final x = _int(raw['x']);
  final y = _int(raw['y']);
  final w = _int(raw['w']);
  final h = _int(raw['h']);
  if (x == null || y == null || w == null || h == null) return null;
  final type =
      _byName(ComponentType.values, raw['type']) ?? ComponentType.single;
  final shape =
      _byName(ButtonShape.values, raw['shape']) ??
      ComponentSpec.of(type).defaultShape;
  final rawLabels = raw['labels'];
  final labels = rawLabels is List
      ? [for (final l in rawLabels) _byName(Label.values, l) ?? Label.none]
      : <Label>[];
  return GeneratedComponent(
    type: type,
    x: x,
    y: y,
    w: w,
    h: h,
    shape: shape,
    labels: labels,
    texts: _list(raw['texts'], decodeText),
    colors: _list(
      raw['colors'],
      (v) => v == noButtonColor ? null : _byName(ButtonColor.values, v),
    ),
  );
}

List<T?> _list<T>(Object? raw, T? Function(Object?) decode) =>
    raw is List ? [for (final v in raw) decode(v)] : <T?>[];

int? _int(Object? v) => switch (v) {
  int() => v,
  num() when v.isFinite => v.round(),
  _ => null,
};

T? _byName<T extends Enum>(List<T> values, Object? name) {
  if (name is! String) return null;
  final key = name.trim().toLowerCase();
  for (final v in values) {
    if (v.name.toLowerCase() == key) return v;
  }
  return null;
}
