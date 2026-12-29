import '../../../../core/domain/erp_enums.dart';

final class AttachmentEntity {
  const AttachmentEntity({
    required this.id,
    required this.orgId,
    this.branchId,
    required this.ownerType,
    required this.ownerId,
    required this.purpose,
    this.storagePath,
    required this.mimeType,
    required this.byteSize,
    required this.createdAt,
    required this.editedAt,
  });

  final String id;
  final String orgId;
  final String? branchId;
  final String ownerType;
  final String ownerId;
  final String purpose;
  final String? storagePath;
  final String mimeType;
  final int byteSize;
  final String createdAt;
  final String editedAt;
}

final class LocalAttachmentFileEntity {
  const LocalAttachmentFileEntity({
    required this.attachmentId,
    required this.localPath,
    required this.uploadStatus,
    this.lastError,
    required this.updatedAt,
  });

  final String attachmentId;
  final String localPath;
  final AttachmentUploadStatus uploadStatus;
  final String? lastError;
  final String updatedAt;
}

