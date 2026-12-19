import 'dart:async';

import 'package:remotify_ir/features/remotes/data/remote_store.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_naming.dart';

/// In-memory cache over [RemoteStore] with change streams.
///
/// Higher-level operations (rename, updateLayout, savePattern) come as thin
/// wrappers around [save] in later commits.
class RemoteRepository {
  RemoteRepository(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final RemoteStore _store;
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
          RemoteNaming.nextDefaultName(_cache.values.map((r) => r.name)),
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
