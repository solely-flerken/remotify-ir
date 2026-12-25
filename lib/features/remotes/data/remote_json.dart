import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:remotify_ir/core/constants.dart';
import 'package:remotify_ir/core/utils/json_text.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/core/utils/uuid.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/remotes/domain/button_color.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_spec.dart';
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/device_type.dart';
import 'package:remotify_ir/features/remotes/domain/label.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

/// Current on-disk schema version of a remote file.
const int remoteSchemaVersion = 1;

void _log(String message) {
  if (kDebugMode) debugPrint('remote_json: $message');
}

Map<String, Object?> encodeRemote(Remote r) => {
  'schemaVersion': remoteSchemaVersion,
  'id': r.id,
  'name': r.name,
  'createdAt': r.createdAt.toUtc().toIso8601String(),
  'updatedAt': r.updatedAt.toUtc().toIso8601String(),
  // Optional additions: absent when unset, so no schemaVersion bump.
  if (r.brand != null) 'brand': r.brand,
  if (r.model != null) 'model': r.model,
  if (r.deviceType != null) 'deviceType': r.deviceType,
  'components': [for (final c in r.components) _encodeComponent(c)],
};

Map<String, Object?> _encodeComponent(Component c) => {
  'id': c.id,
  'type': c.type.name,
  'x': c.x,
  'y': c.y,
  'w': c.w,
  'h': c.h,
  'shape': c.shape.name,
  'buttons': [for (final b in c.buttons) _encodeButton(b)],
};

Map<String, Object?> _encodeButton(RemoteButton b) => {
  'id': b.id,
  'slot': b.slot,
  'label': b.label.name,
  'pattern': b.pattern?.pulses,
  // Optional additions: absent when unset, so no schemaVersion bump.
  if (b.text != null) 'text': b.text,
  if (b.color != null) 'color': b.color!.name,
  if (b.pattern case final p? when p.carrierHz != irCarrierHz)
    'carrierHz': p.carrierHz,
  'toggled': ?b.pattern?.toggled,
};

/// Decodes a remote file. Lenient: unknown values are repaired, not rejected.
Result<Remote> decodeRemote(Object? json) {
  try {
    if (json is! Map) return const Err('not a remote file');
    final version = json['schemaVersion'];
    if (version is! int || version < 1) return const Err('not a remote file');
    if (version > remoteSchemaVersion) {
      return Err('unsupported schemaVersion $version');
    }
    switch (version) {
      case 1:
        // Future migrations: upgrade the map here before decoding.
        break;
    }
    final id = json['id'];
    final name = json['name'];
    final createdAt = json['createdAt'];
    final updatedAt = json['updatedAt'];
    if (id is! String || name is! String) {
      return const Err('missing id or name');
    }
    if (createdAt is! String || updatedAt is! String) {
      return const Err('missing dates');
    }
    final rawComponents = json['components'];
    final components = <Component>[];
    if (rawComponents is List) {
      for (final raw in rawComponents) {
        final c = _decodeComponent(raw);
        if (c != null) components.add(c);
      }
    }
    return Ok(
      Remote(
        id: id,
        name: name,
        components: components,
        createdAt: DateTime.parse(createdAt).toUtc(),
        updatedAt: DateTime.parse(updatedAt).toUtc(),
        brand: decodeText(json['brand']),
        model: decodeText(json['model']),
        deviceType: decodeDeviceType(json['deviceType']),
      ),
    );
  } on Object catch (e) {
    return Err('invalid remote: $e');
  }
}

Component? _decodeComponent(Object? raw) {
  if (raw is! Map) {
    _log('skipping non-object component');
    return null;
  }
  final type = _byName(ComponentType.values, raw['type']);
  if (type == null) {
    _log('skipping component with unknown type ${raw['type']}');
    return null;
  }
  final id = raw['id'];
  if (id is! String) {
    _log('skipping component without id');
    return null;
  }
  final spec = ComponentSpec.of(type);
  final shape = _byName(ButtonShape.values, raw['shape']) ?? spec.defaultShape;

  final stored = <Map<Object?, Object?>>[
    if (raw['buttons'] is List)
      for (final b in raw['buttons'] as List)
        if (b is Map) b,
  ];
  final buttons = <RemoteButton>[];
  var repaired = stored.length != spec.slots.length;
  for (var i = 0; i < spec.slots.length; i++) {
    final slot = spec.slots[i];
    Map<Object?, Object?>? found;
    for (final b in stored) {
      if (b['slot'] == slot) {
        found = b;
        break;
      }
    }
    if (found == null) {
      repaired = true;
      buttons.add(
        RemoteButton(id: newId(), slot: slot, label: spec.defaultLabels[i]),
      );
    } else {
      buttons.add(_decodeButton(found, slot));
    }
  }
  if (repaired) _log('repaired buttons of component $id (${type.name})');

  return Component(
    id: id,
    type: type,
    x: max(0, _int(raw['x'], 0)),
    y: max(0, _int(raw['y'], 0)),
    w: _int(raw['w'], spec.defaultW) < spec.minW
        ? spec.minW
        : _int(raw['w'], spec.defaultW),
    h: _int(raw['h'], spec.defaultH) < spec.minH
        ? spec.minH
        : _int(raw['h'], spec.defaultH),
    shape: shape,
    buttons: buttons,
  );
}

RemoteButton _decodeButton(Map<Object?, Object?> raw, String slot) {
  final id = raw['id'];
  return RemoteButton(
    id: id is String ? id : newId(),
    slot: slot,
    label: _byName(Label.values, raw['label']) ?? Label.none,
    pattern: _decodePattern(raw['pattern'], raw['carrierHz'], raw['toggled']),
    text: fitButtonText(decodeText(raw['text'])),
    color: _byName(ButtonColor.values, raw['color']),
  );
}

IrPattern? _decodePattern(Object? raw, Object? carrierHz, Object? toggled) {
  if (raw == null) return null;
  final pulses = _decodePulses(raw);
  if (pulses == null) {
    _log('dropping invalid pattern');
    return null;
  }
  return IrPattern(
    pulses,
    carrierHz: carrierHz is int && carrierHz > 0 ? carrierHz : irCarrierHz,
    toggled: _decodePulses(toggled),
  );
}

List<int>? _decodePulses(Object? raw) =>
    raw is List && raw.isNotEmpty && raw.every((e) => e is int && e > 0)
    ? raw.cast<int>()
    : null;

int _int(Object? v, int fallback) => v is num ? v.toInt() : fallback;

T? _byName<T extends Enum>(List<T> values, Object? s) {
  if (s is! String) return null;
  for (final v in values) {
    if (v.name == s) return v;
  }
  return null;
}
