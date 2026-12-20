import 'dart:typed_data';

import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/generation/domain/generated_remote.dart';
import 'package:remotify_ir/features/remotes/domain/component.dart';

/// Turns a photo of a Physical Remote into a [GeneratedRemote].
///
/// Provider-agnostic: the UI only knows this interface. Never throws; every
/// failure is an [Err] whose `reason` is a `GenerationFailure`.
abstract interface class RemoteGenerator {
  /// [jpegBytes] is a JPEG, already downscaled.
  Future<Result<GeneratedRemote>> generate(Uint8List jpegBytes);

  /// Checks [current] (a layout made from this photo, origin-normalised)
  /// against the photo and returns the complete corrected layout. A
  /// non-blank [note] is a change the user asked for; without one it only
  /// verifies. [jpegBytes] is a JPEG, already downscaled.
  Future<Result<GeneratedRemote>> refine(
    Uint8List jpegBytes,
    List<Component> current, {
    String? note,
  });
}
