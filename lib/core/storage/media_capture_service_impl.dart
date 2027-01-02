import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/attachments/domain/params/attachment_params.dart';
import '../../features/attachments/domain/usecases/record_attachment_usecase.dart';
import '../errors/app_error.dart';
import '../errors/result.dart';
import '../sync/sync_metadata.dart';
import 'media_capture_models.dart';
import 'media_capture_service.dart';
import 'media_image_compressor.dart';

final class MediaCaptureServiceImpl implements MediaCaptureService {
  MediaCaptureServiceImpl({
    required this._recordAttachment,
    ImagePicker? imagePicker,
    Future<Directory> Function()? supportDirectoryProvider,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _supportDirectoryProvider =
            supportDirectoryProvider ?? getApplicationSupportDirectory;

  final RecordAttachmentUseCase _recordAttachment;
  final ImagePicker _imagePicker;
  final Future<Directory> Function() _supportDirectoryProvider;

  @override
  bool get supportsCamera => Platform.isAndroid || Platform.isIOS;

  @override
  Future<Result<Uint8List?>> pickImageBytes({
    required MediaSourceKind source,
  }) async {
    try {
      // Use image_picker on all platforms: Android/iOS support camera &
      // gallery; Linux/Windows delegate to native GTK/Win32 file_selector
      // dialogs (avoiding XDG Desktop Portal errors on Linux desktops).
      final picked = await _imagePicker.pickImage(
        source: supportsCamera && source == MediaSourceKind.camera
            ? ImageSource.camera
            : ImageSource.gallery,
      );
      if (picked == null) return const Success(null);
      return Success(await picked.readAsBytes());
    } catch (error, stackTrace) {
      debugPrint('[MediaCaptureService] pickImageBytes failed: $error\n$stackTrace');
      return const Failure(LocalError.media);
    }
  }

  @override
  Future<Result<SavedMediaAttachment>> saveCompressedImage({
    required Uint8List croppedBytes,
    required MediaPreset preset,
    required ActingContext actor,
    required String ownerType,
    required String ownerId,
    required String purpose,
    bool branchScoped = true,
  }) async {
    File? writtenFile;
    try {
      final compressed = await compressImageInBackground(
        croppedBytes,
        preset: preset,
      );
      final attachmentId = ActingContext.newId();
      final supportDir = await _supportDirectoryProvider();
      final targetDir = Directory(
        p.join(supportDir.path, 'attachments', actor.orgId, ownerType),
      );
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      final localPath = p.join(targetDir.path, '$attachmentId.jpg');
      writtenFile = File(localPath);
      await writtenFile.writeAsBytes(compressed.bytes, flush: true);

      final result = await _recordAttachment(
        actor,
        RecordAttachmentParams(
          id: attachmentId,
          ownerType: ownerType,
          ownerId: ownerId,
          purpose: purpose,
          localPath: localPath,
          mimeType: compressed.mimeType,
          byteSize: compressed.byteSize,
          branchScoped: branchScoped,
        ),
      );

      switch (result) {
        case Success():
          return Success(
            SavedMediaAttachment(
              attachmentId: attachmentId,
              localPath: localPath,
              mimeType: compressed.mimeType,
              byteSize: compressed.byteSize,
            ),
          );
        case Failure(:final error):
          await _safeDelete(writtenFile);
          return Failure(error);
      }
    } catch (_) {
      await _safeDelete(writtenFile);
      return const Failure(LocalError.media);
    }
  }

  Future<void> _safeDelete(File? file) async {
    if (file == null) return;
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup if persisting metadata fails.
    }
  }
}

