import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/remotes/domain/remote.dart';
import 'package:remotify_ir/features/remotes/remotes_providers.dart';

/// Working copy of a remote being edited. Loaded once; later repository
/// emissions do not reset it.
class EditorController extends AsyncNotifier<Remote?> {
  EditorController(this.remoteId);

  final String remoteId;

  @override
  Future<Remote?> build() =>
      ref.read(remoteRepositoryProvider).watch(remoteId).first;

  void rename(String name) {
    final r = state.value;
    if (r == null) return;
    state = AsyncData(r.copyWith(name: name));
  }
}

final editorControllerProvider = AsyncNotifierProvider.autoDispose
    .family<EditorController, Remote?, String>(EditorController.new);
