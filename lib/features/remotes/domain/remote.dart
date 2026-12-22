import 'package:remotify_ir/core/utils/uuid.dart';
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
  }) : components = List.unmodifiable(components);

  factory Remote.create({
    required String name,
    List<Component> components = const [],
    DateTime? now,
  }) {
    final ts = now ?? DateTime.now().toUtc();
    return Remote(
      id: newId(),
      name: name,
      components: components,
      createdAt: ts,
      updatedAt: ts,
    );
  }

  final String id;
  final String name;
  final List<Component> components;
  final DateTime createdAt;
  final DateTime updatedAt;

  Iterable<RemoteButton> get allButtons => components.expand((c) => c.buttons);

  int get buttonCount => allButtons.length;

  int get mappedCount => allButtons.where((b) => b.isMapped).length;

  int get unmappedCount => buttonCount - mappedCount;

  bool get isFullyUnmapped => buttonCount > 0 && mappedCount == 0;

  /// Does not touch [updatedAt] by itself.
  Remote copyWith({
    String? name,
    List<Component>? components,
    DateTime? updatedAt,
  }) {
    return Remote(
      id: id,
      name: name ?? this.name,
      components: components ?? this.components,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// A copy with the button that has [button]'s id replaced by it.
  Remote replaceButton(RemoteButton button) => copyWith(
    components: [
      for (final c in components)
        c.buttons.any((b) => b.id == button.id)
            ? c.copyWith(
                buttons: [
                  for (final b in c.buttons) b.id == button.id ? button : b,
                ],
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
        _listEquals(other.components, components) &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, Object.hashAll(components), createdAt, updatedAt);

  @override
  String toString() =>
      'Remote(id: $id, name: $name, components: ${components.length})';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
