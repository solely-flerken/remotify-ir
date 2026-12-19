import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:remotify_ir/core/utils/result.dart';
import 'package:remotify_ir/features/generation/domain/generation_failure.dart';

/// Longest edge of the photo sent to the model, in px. The API scales larger
/// images down anyway, so more would only cost upload time.
const int generationMaxImageEdge = 1568;

/// JPEG quality of the photo sent to the model.
const int generationJpegQuality = 85;

/// Re-encodes a picked photo (JPEG, PNG, WebP, ...) as an upright JPEG with
/// the long edge at most [generationMaxImageEdge] px and no metadata.
/// Runs in a background isolate. Never throws; undecodable input (e.g. HEIC)
/// is an [Err] with [GenerationFailure.unreadableImage]. Nothing is stored.
Future<Result<Uint8List>> downscaleForGeneration(Uint8List bytes) async {
  try {
    final jpeg = await Isolate.run(() => _downscale(bytes));
    if (jpeg == null) {
      return _fail('not a decodable image (${bytes.length} bytes)');
    }
    return Ok(jpeg);
  } on Object catch (e) {
    // Corrupt data can throw ImageException, RangeError, etc. in the isolate.
    return _fail('$e');
  }
}

Uint8List? _downscale(Uint8List bytes) {
  var image = img.decodeImage(bytes);
  if (image == null) return null;
  // Turn the pixels upright so the model sees what the user saw.
  final ifd = image.exif.imageIfd;
  if (ifd.hasOrientation && ifd.orientation != 1) {
    image = img.bakeOrientation(image);
  }
  if (math.max(image.width, image.height) > generationMaxImageEdge) {
    image = image.width >= image.height
        ? img.copyResize(
            image,
            width: generationMaxImageEdge,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: generationMaxImageEdge,
            interpolation: img.Interpolation.average,
          );
  }
  // encodeJpg writes any EXIF back; drop it (GPS, camera) before upload.
  image.exif = img.ExifData();
  return img.encodeJpg(image, quality: generationJpegQuality);
}

Err<Uint8List> _fail(String detail) {
  if (kDebugMode) debugPrint('image_downscaler: unreadableImage: $detail');
  return Err(detail, reason: GenerationFailure.unreadableImage);
}
