import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'media_capture_models.dart';

/// Pure-Dart image compression helper (safe across Windows, Linux, Android).
///
/// Bakes EXIF orientation, shrinks only when the longest edge exceeds
/// [maxLongEdge] (preserving aspect ratio), and encodes as JPEG keeping color.
CompressedMediaResult compressImageBytes(
  Uint8List rawBytes, {
  required int maxLongEdge,
  required int jpegQuality,
}) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) {
    throw const FormatException('Could not decode image bytes');
  }

  final oriented = img.bakeOrientation(decoded);
  final img.Image resized;
  if (oriented.width > maxLongEdge || oriented.height > maxLongEdge) {
    if (oriented.width >= oriented.height) {
      resized = img.copyResize(
        oriented,
        width: maxLongEdge,
        interpolation: img.Interpolation.average,
      );
    } else {
      resized = img.copyResize(
        oriented,
        height: maxLongEdge,
        interpolation: img.Interpolation.average,
      );
    }
  } else {
    resized = oriented;
  }

  final encoded = Uint8List.fromList(
    img.encodeJpg(resized, quality: jpegQuality.clamp(1, 100)),
  );
  return CompressedMediaResult(
    bytes: encoded,
    mimeType: 'image/jpeg',
    byteSize: encoded.length,
    width: resized.width,
    height: resized.height,
  );
}

/// Runs [compressImageBytes] off the UI thread.
Future<CompressedMediaResult> compressImageInBackground(
  Uint8List rawBytes, {
  required MediaPreset preset,
}) =>
    Isolate.run(
      () => compressImageBytes(
        rawBytes,
        maxLongEdge: preset.maxLongEdge,
        jpegQuality: preset.jpegQuality,
      ),
    );

