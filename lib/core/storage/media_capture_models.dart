import 'dart:typed_data';

/// Source used to obtain a raw image before mandatory cropping.
enum MediaSourceKind {
  gallery,
  camera,
}

/// Crop aspect ratio and compression targets aligned with
/// `docs/architecture/ATTACHMENTS_AND_STORAGE.md`.
final class MediaPreset {
  const MediaPreset({
    this.aspectRatio,
    required this.maxLongEdge,
    required this.jpegQuality,
  });

  /// Fixed crop aspect ratio (`width / height`), or `null` for free-form.
  final double? aspectRatio;
  final int maxLongEdge;
  final int jpegQuality;

  /// ISO ID-1 standard card ratio (1.586:1), color preserved for readability.
  static const idCard = MediaPreset(
    aspectRatio: 1.586,
    maxLongEdge: 1600,
    jpegQuality: 82,
  );

  /// Square catalog photo preset (1:1) for consistent grid cards.
  static const productPhoto = MediaPreset(
    aspectRatio: 1.0,
    maxLongEdge: 1200,
    jpegQuality: 80,
  );

  /// Free-form tall/short paper invoice preset.
  static const invoice = MediaPreset(
    maxLongEdge: 1800,
    jpegQuality: 80,
  );
}

final class CompressedMediaResult {
  const CompressedMediaResult({
    required this.bytes,
    required this.mimeType,
    required this.byteSize,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final String mimeType;
  final int byteSize;
  final int width;
  final int height;
}

final class SavedMediaAttachment {
  const SavedMediaAttachment({
    required this.attachmentId,
    required this.localPath,
    required this.mimeType,
    required this.byteSize,
  });

  final String attachmentId;
  final String localPath;
  final String mimeType;
  final int byteSize;
}

