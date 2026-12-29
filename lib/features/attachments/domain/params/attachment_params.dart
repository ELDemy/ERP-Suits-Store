import '../../../../core/domain/erp_enums.dart';

/// Encapsulated parameters for recording synced attachment metadata and its
/// device-only upload queue entry.
final class RecordAttachmentParams {
  const RecordAttachmentParams({
    required this.ownerType,
    required this.ownerId,
    required this.purpose,
    required this.localPath,
    required this.mimeType,
    required this.byteSize,
    this.branchScoped = true,
    this.id,
  });

  final String ownerType;
  final String ownerId;
  final String purpose;
  final String localPath;
  final String mimeType;
  final int byteSize;
  final bool branchScoped;
  final String? id;
}

final class UpdateAttachmentUploadStatusParams {
  const UpdateAttachmentUploadStatusParams({
    required this.attachmentId,
    required this.status,
    this.storagePath,
    this.lastError,
    required this.updatedAtIso,
  });

  final String attachmentId;
  final AttachmentUploadStatus status;
  final String? storagePath;
  final String? lastError;
  final String updatedAtIso;
}

