import 'dart:ui' show Offset;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/editor/domain/placement.dart' as domain;
import 'package:remotify_ir/features/remotes/domain/component_type.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';

/// Working copy of a remote being edited. Loaded once; later repository
/// emissions do not reset it.
class EditorController extends AsyncNotifier<Remote?> {
  EditorController(this.remoteId);

  /// Null means a new blank draft.
  final String? remoteId;
  String? _initialName;

  @override
  Future<Remote?> build() async {
    final id = remoteId;
    final repo = ref.read(remoteRepositoryProvider);
    final result = id == null
        ? await repo.newDraft()
        : await repo.watch(id).first;
    _initialName = result?.name;
    return result;
  }

  Future<Remote?> save() async {
    final r = state.value;
    if (r == null) return null;
    var name = r.name.trim();
    if (name.isEmpty) name = _initialName ?? r.name;
    final saved = await ref
        .read(remoteRepositoryProvider)
        .save(r.copyWith(name: name));
    state = AsyncData(saved);
    return saved;
  }

  void rename(String name) {
    final r = state.value;
    if (r == null) return;
    state = AsyncData(r.copyWith(name: name));
  }

  domain.Placement? placementAt(ComponentType t, Offset gridPx) {
    final r = state.value;
    if (r == null) return null;
    return domain.placementAt(r.components, t, gridPx);
  }

  void addComponent(ComponentType t, Offset gridPx) {
    final r = state.value;
    if (r == null) return;
    final p = placementAt(t, gridPx);
    if (p == null || !p.valid) return;
    state = AsyncData(
      r.copyWith(components: domain.addAt(r.components, t, p.box)),
    );
  }

  void removeComponent(String id) {
    final r = state.value;
    if (r == null) return;
    state = AsyncData(
      r.copyWith(components: domain.removeById(r.components, id)),
    );
  }
}

final editorControllerProvider = AsyncNotifierProvider.autoDispose
    .family<EditorController, Remote?, String?>(EditorController.new);
