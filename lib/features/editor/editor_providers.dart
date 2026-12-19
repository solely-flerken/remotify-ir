import 'dart:ui' show Offset;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/editor/domain/placement.dart' as domain;
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_template.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';

/// An unsaved draft handed to the next new-remote editor (e.g. by the
/// generating screen). A plain holder, not provider state: the editor takes
/// it while its controller builds, where changing provider state isn't
/// allowed. In memory only.
class PendingDraft {
  Remote? _draft;

  void set(Remote draft) => _draft = draft;

  /// Returns the draft and clears it, so it is used at most once.
  Remote? take() {
    final draft = _draft;
    _draft = null;
    return draft;
  }
}

final pendingDraftProvider = Provider<PendingDraft>((ref) => PendingDraft());

/// Working copy of a remote being edited. Loaded once; later repository
/// emissions do not reset it.
class EditorController extends AsyncNotifier<Remote?> {
  EditorController(this.remoteId);

  /// Null means a new unsaved draft: the pending one if any, else blank.
  final String? remoteId;
  String? _initialName;

  @override
  Future<Remote?> build() async {
    final id = remoteId;
    final repo = ref.read(remoteRepositoryProvider);
    final Remote? result;
    if (id == null) {
      // Always take, so a pending draft never outlives this editor.
      result = ref.read(pendingDraftProvider).take() ?? await repo.newDraft();
    } else {
      result = await repo.watch(id).first;
    }
    _initialName = result?.name;
    if (result == null) return null;
    return result.copyWith(components: domain.centerInField(result.components));
  }

  Future<Remote?> save() async {
    final r = state.value;
    if (r == null) return null;
    var name = r.name.trim();
    if (name.isEmpty) name = _initialName ?? r.name;
    final saved = await ref
        .read(remoteRepositoryProvider)
        .save(
          r.copyWith(
            name: name,
            components: domain.normalizeOrigin(r.components),
          ),
        );
    // Stay in field coordinates so the view doesn't jump.
    state = AsyncData(saved.copyWith(components: r.components));
    return saved;
  }

  void rename(String name) {
    final r = state.value;
    if (r == null) return;
    state = AsyncData(r.copyWith(name: name));
  }

  domain.Placement? placementAt(ComponentTemplate t, Offset gridPx) {
    final r = state.value;
    if (r == null) return null;
    return domain.placementAt(r.components, t, gridPx);
  }

  void addComponent(ComponentTemplate t, Offset gridPx) {
    final r = state.value;
    if (r == null) return;
    final p = placementAt(t, gridPx);
    if (p == null || !p.valid) return;
    state = AsyncData(
      r.copyWith(components: domain.addAt(r.components, t, p.box)),
    );
  }

  domain.Placement? movePlacementAt(Component c, Offset originPx) {
    final r = state.value;
    if (r == null) return null;
    return domain.movePlacementAt(r.components, c, originPx);
  }

  void moveComponent(Component c, Offset originPx) {
    final r = state.value;
    if (r == null) return;
    final p = movePlacementAt(c, originPx);
    if (p == null || !p.valid) return;
    if (p.box.x == c.x && p.box.y == c.y) return;
    state = AsyncData(
      r.copyWith(components: domain.moveTo(r.components, c.id, p.box)),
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
