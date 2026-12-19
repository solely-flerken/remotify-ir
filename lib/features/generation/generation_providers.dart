import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remotify_ir/features/generation/data/anthropic_remote_generator.dart';
import 'package:remotify_ir/features/generation/domain/remote_generator.dart';

final remoteGeneratorProvider = Provider<RemoteGenerator>((ref) {
  final generator = AnthropicRemoteGenerator();
  ref.onDispose(generator.dispose);
  return generator;
});

/// The photo picked on the New remote screen, waiting for the generating
/// screen. Held in memory only and never written to disk; it is lost on
/// process death. The generating screen reads it once with [take].
class PendingPhoto extends Notifier<Uint8List?> {
  @override
  Uint8List? build() => null;

  void set(Uint8List bytes) => state = bytes;

  /// Returns the photo and clears it, so it isn't held longer than needed.
  /// Null if there is none (e.g. the app was restarted on that route).
  Uint8List? take() {
    final bytes = state;
    state = null;
    return bytes;
  }
}

final pendingPhotoProvider = NotifierProvider<PendingPhoto, Uint8List?>(
  PendingPhoto.new,
);
