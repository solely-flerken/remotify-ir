import 'dart:typed_data';

import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/generation/domain/generated_remote.dart';

/// Turns a photo of a Physical Remote into a [GeneratedRemote].
///
/// Provider-agnostic: the UI only knows this interface. Never throws; every
/// failure is an [Err] whose `reason` is a `GenerationFailure`.
abstract interface class RemoteGenerator {
  /// [jpegBytes] is a JPEG, already downscaled.
  Future<Result<GeneratedRemote>> generate(Uint8List jpegBytes);
}
