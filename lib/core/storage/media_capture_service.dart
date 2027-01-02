import 'dart:typed_data';

import '../errors/result.dart';
import '../sync/sync_metadata.dart';
import 'media_capture_models.dart';

/// Narrow cross-platform contract for picking/capturing, compressing, saving
/// to app-owned storage, and enqueueing attachments for Backblaze B2 upload.
abstract interface class MediaCaptureService {
  /// Whether the current device supports live camera capture in the UI.
  bool get supportsCamera;

  /// Picks or captures raw image bytes. Returns `Success(null)` if cancelled.
  Future<Result<Uint8List?>> pickImageBytes({
    required MediaSourceKind source,
  });

  /// Compresses [croppedBytes] off the UI thread using [preset], writes to
  /// app-owned private storage, and atomically records synced `attachments`
  /// metadata plus its `local_attachment_files` upload queue row.
  Future<Result<SavedMediaAttachment>> saveCompressedImage({
    required Uint8List croppedBytes,
    required MediaPreset preset,
    required ActingContext actor,
    required String ownerType,
    required String ownerId,
    required String purpose,
    bool branchScoped = true,
  });
}

