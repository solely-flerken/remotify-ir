import 'dart:typed_data';
import 'dart:ui' show Offset;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/editor/domain/placement.dart' as domain;
import 'package:remotify_ir/features/generation/domain/post_process.dart';
import 'package:remotify_ir/features/generation/generation_providers.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';
import 'package:remotify_ir/features/remotes/domain/component_template.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/domain/remote_button.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';

/// An unsaved draft handed to the next new-remote editor (e.g. by the
/// generating screen). A plain holder, not provider state: the editor takes
/// it while its controller builds, where changing provider state isn't
/// allowed. In memory only.
///
/// A generated draft also carries the downscaled photo it came from, so it
/// can be refined; the photo is never written to disk.
class PendingDraft {
  ({Remote draft, Uint8List? photo})? _pending;

  void set(Remote draft, {Uint8List? photo}) =>
      _pending = (draft: draft, photo: photo);

  /// Returns the draft and its photo and clears them, so they are used at
  /// most once.
  ({Remote draft, Uint8List? photo})? take() {
    final pending = _pending;
    _pending = null;
    return pending;
  }
}

final pendingDraftProvider = Provider<PendingDraft>((ref) => PendingDraft());

/// Longest note the user can give [EditorController.refine].
const int maxRefineNoteLength = 300;

/// The [Err] message [EditorController.refine] gives when it was cancelled.
const String refineCancelled = 'cancelled';

/// Working copy of a remote being edited. Loaded once; later repository
/// emissions do not reset it.
class EditorController extends AsyncNotifier<Remote?> {
  EditorController(this.remoteId);

  /// Null means a new unsaved draft: the pending one if any, else blank.
  final String? remoteId;
  String? _initialName;

  /// The photo a generated draft came from, in memory only. Dropped on save
  /// and with the controller (autoDispose).
  Uint8List? _photo;

  /// Whether the draft can be refined with AI: it came from generation and
  /// still has its photo. Read it in build; saving rebuilds the screen.
  bool get canRefine => _photo != null;

  /// Bumped by [cancelRefine]; a [refine] started before it drops its result.
  int _refineRun = 0;

  /// Makes any refine in flight drop its result.
  void cancelRefine() => _refineRun++;

  @override
  Future<Remote?> build() async {
    final id = remoteId;
    final repo = ref.read(remoteRepositoryProvider);
    final Remote? result;
    if (id == null) {
      // Always take, so a pending draft never outlives this editor.
      final pending = ref.read(pendingDraftProvider).take();
      _photo = pending?.photo;
      result = pending?.draft ?? await repo.newDraft();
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
    // The photo must not outlive the unsaved draft.
    _photo = null;
    // Stay in field coordinates so the view doesn't jump.
    state = AsyncData(saved.copyWith(components: r.components));
    return saved;
  }

  /// Asks the generator to re-check the layout against the photo, applying
  /// [note] if given (at most [maxRefineNoteLength] characters). On Ok the
  /// components are replaced; on Err the draft is unchanged.
  Future<Result<void>> refine({String? note}) async {
    final photo = _photo;
    final r = state.value;
    if (photo == null || r == null) return const Err('nothing to refine');
    final run = _refineRun;
    var trimmed = note?.trim() ?? '';
    if (trimmed.length > maxRefineNoteLength) {
      trimmed = trimmed.substring(0, maxRefineNoteLength);
    }
    final refined = await ref
        .read(remoteGeneratorProvider)
        .refine(
          photo,
          domain.normalizeOrigin(r.components),
          note: trimmed.isEmpty ? null : trimmed,
        );
    if (!ref.mounted || run != _refineRun) return const Err(refineCancelled);
    switch (refined) {
      case Ok(:final value):
        switch (postProcessComponents(value.components)) {
          case Ok(value: final components):
            final current = state.value ?? r;
            state = AsyncData(
              current.copyWith(components: domain.centerInField(components)),
            );
            return const Ok(null);
          case Err(:final message, :final reason):
            return Err(message, reason: reason);
        }
      case Err(:final message, :final reason):
        return Err(message, reason: reason);
    }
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

  /// Replaces the button with [button]'s id; does nothing if it is unchanged
  /// or not found.
  void updateButton(RemoteButton button) {
    final r = state.value;
    if (r == null) return;
    final next = r.replaceButton(button);
    if (next == r) return;
    state = AsyncData(next);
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
