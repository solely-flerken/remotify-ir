import 'dart:async';

import 'package:remotify_ir/core/utils/uuid.dart';
import 'package:remotify_ir/features/remotes/data/remote_store.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_naming.dart';

/// How many imported remotes were added, replaced an older copy, or were
/// skipped because the phone's copy is the same or newer.
typedef ImportResult = ({int added, int updated, int unchanged});

/// In-memory cache over [RemoteStore] with change streams.
///
/// Every change goes through [create], [save], [importAll] or [delete], which
/// update the cache, notify watchers and write the remote's file.
class RemoteRepository {
  RemoteRepository(
    this._store, {
    required this._defaultNameBase,
    required this._defaultNameBases,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final RemoteStore _store;
  final String Function() _defaultNameBase;
  final Iterable<String> _defaultNameBases;
  final DateTime Function() _clock;
  final _cache = <String, Remote>{};
  final _changes = StreamController<void>.broadcast();
  Future<void>? _loading;

  Future<void> _ensureLoaded() {
    return _loading ??= () async {
      try {
        final all = await _store.listAll();
        for (final r in all) {
          _cache.putIfAbsent(r.id, () => r);
        }
      } catch (_) {
        _loading = null;
        rethrow;
      }
    }();
  }

  List<Remote> _sorted() {
    final list = _cache.values.toList();
    list.sort((a, b) {
      final c = a.createdAt.compareTo(b.createdAt);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
    return list;
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Stream<List<Remote>> watchAll() async* {
    await _ensureLoaded();
    yield* Stream.multi((c) {
      c.add(_sorted());
      final s = _changes.stream.listen((_) => c.add(_sorted()));
      c.onCancel = s.cancel;
    });
  }

  Stream<Remote?> watch(String id) =>
      watchAll().map((_) => _cache[id]).distinct();

  Remote? byId(String id) => _cache[id];

  /// Builds a new remote with a default name without persisting it.
  Future<Remote> newDraft({
    String? name,
    List<Component> components = const [],
  }) async {
    await _ensureLoaded();
    return Remote.create(
      name:
          name ??
          RemoteNaming.nextDefaultName(
            _cache.values.map((r) => r.name),
            base: _defaultNameBase(),
            bases: _defaultNameBases,
          ),
      components: components,
      now: _clock().toUtc(),
    );
  }

  Future<Remote> create({
    String? name,
    List<Component> components = const [],
  }) async => _put(await newDraft(name: name, components: components));

  Future<Remote> save(Remote r) async {
    await _ensureLoaded();
    return _put(r.copyWith(updatedAt: _clock().toUtc()));
  }

  /// Current remotes, oldest first.
  Future<List<Remote>> all() async {
    await _ensureLoaded();
    return _sorted();
  }

  /// Saves imported [remotes], matching them to existing ones by id.
  ///
  /// A remote with a new id is added as it is. One whose id already exists
  /// replaces it only when its [Remote.updatedAt] is later; otherwise the
  /// existing remote is kept. Ids that are unsafe as file names get a fresh
  /// id and are added.
  Future<ImportResult> importAll(List<Remote> remotes) async {
    await _ensureLoaded();
    var added = 0;
    var updated = 0;
    var unchanged = 0;
    final changed = <String, Remote>{};
    for (final imported in remotes) {
      final r = _safeId.hasMatch(imported.id)
          ? imported
          : Remote(
              id: newId(),
              name: imported.name,
              components: imported.components,
              createdAt: imported.createdAt,
              updatedAt: imported.updatedAt,
            );
      final existing = _cache[r.id];
      if (existing == null) {
        added++;
      } else if (r.updatedAt.isAfter(existing.updatedAt)) {
        // A remote added earlier in this import counts once, as added.
        if (!changed.containsKey(r.id)) updated++;
      } else {
        unchanged++;
        continue;
      }
      _cache[r.id] = r;
      changed[r.id] = r;
    }
    if (changed.isEmpty) {
      return (added: added, updated: updated, unchanged: unchanged);
    }
    _emit();
    for (final r in changed.values) {
      await _store.write(r);
    }
    return (added: added, updated: updated, unchanged: unchanged);
  }

  /// Ids the store can use as a file name.
  static final _safeId = RegExp(r'^[A-Za-z0-9-]{1,64}$');

  Future<void> delete(String id) async {
    await _ensureLoaded();
    _cache.remove(id);
    _emit();
    await _store.delete(id);
  }

  Future<Remote> _put(Remote r) async {
    _cache[r.id] = r;
    _emit();
    await _store.write(r);
    return r;
  }

  void dispose() => _changes.close();
}
