import 'package:remotify_ir/core/utils/list_equals.dart';
import 'package:remotify_ir/core/utils/uuid.dart';
import 'package:remotify_ir/features/hardware/domain/ir_pattern.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';

/// A user-built remote: a named collection of placed components.
class Remote {
  Remote({
    required this.id,
    required this.name,
    required List<Component> components,
    required this.createdAt,
    required this.updatedAt,
    this.brand,
    this.model,
    this.deviceType,
  }) : components = List.unmodifiable(components);

  factory Remote.create({
    required String name,
    List<Component> components = const [],
    DateTime? now,
    String? brand,
    String? model,
    String? deviceType,
  }) {
    final ts = now ?? DateTime.now().toUtc();
    return Remote(
      id: newId(),
      name: name,
      components: components,
      createdAt: ts,
      updatedAt: ts,
      brand: brand,
      model: model,
      deviceType: deviceType,
    );
  }

  final String id;
  final String name;
  final List<Component> components;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Of the physical remote, as printed on it; null when unknown.
  final String? brand;
  final String? model;

  /// One of deviceTypes; null when unknown.
  final String? deviceType;

  Iterable<RemoteButton> get allButtons => components.expand((c) => c.buttons);

  int get buttonCount => allButtons.length;

  int get mappedCount => allButtons.where((b) => b.isMapped).length;

  int get unmappedCount => buttonCount - mappedCount;

  bool get isFullyUnmapped => buttonCount > 0 && mappedCount == 0;

  /// Does not touch [updatedAt] by itself.
  Remote copyWith({
    String? id,
    String? name,
    List<Component>? components,
    DateTime? updatedAt,
  }) {
    return Remote(
      id: id ?? this.id,
      name: name ?? this.name,
      components: components ?? this.components,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      brand: brand,
      model: model,
      deviceType: deviceType,
    );
  }

  /// A copy with the button that has [button]'s id replaced by it.
  Remote replaceButton(RemoteButton button) =>
      _mapButtons((b) => b.id == button.id, (_) => button);

  /// A copy in which each button named in [signals] by id has the signal
  /// given for it; null clears it. Ids of no button here are ignored.
  Remote withSignals(Map<String, IrPattern?> signals) => _mapButtons(
    (b) => signals.containsKey(b.id),
    (b) =>
        b.copyWith(pattern: signals[b.id], clearPattern: signals[b.id] == null),
  );

  /// A copy with each button [hit] picks swapped for [change] of it. Only
  /// components holding such a button are copied.
  Remote _mapButtons(
    bool Function(RemoteButton) hit,
    RemoteButton Function(RemoteButton) change,
  ) => copyWith(
    components: [
      for (final c in components)
        c.buttons.any(hit)
            ? c.copyWith(
                buttons: [for (final b in c.buttons) hit(b) ? change(b) : b],
              )
            : c,
    ],
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Remote &&
        other.id == id &&
        other.name == name &&
        listEquals(other.components, components) &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.brand == brand &&
        other.model == model &&
        other.deviceType == deviceType;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    Object.hashAll(components),
    createdAt,
    updatedAt,
    brand,
    model,
    deviceType,
  );

  @override
  String toString() =>
      'Remote(id: $id, name: $name, brand: $brand, model: $model, '
      'deviceType: $deviceType, components: ${components.length})';
}
