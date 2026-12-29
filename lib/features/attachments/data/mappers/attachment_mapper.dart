import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/params/attachment_params.dart';

extension RecordAttachmentParamsMapper on RecordAttachmentParams {
  AttachmentEntity toMetadataEntity({
    required String id,
    required ActingContext actor,
    required String now,
  }) =>
      AttachmentEntity(
        id: id,
        orgId: actor.orgId,
        branchId: branchScoped ? actor.branchId : null,
        ownerType: ownerType,
        ownerId: ownerId,
        purpose: purpose,
        mimeType: mimeType,
        byteSize: byteSize,
        createdAt: now,
        editedAt: now,
      );

  LocalAttachmentFileEntity toLocalFileEntity({
    required String attachmentId,
    required String now,
  }) =>
      LocalAttachmentFileEntity(
        attachmentId: attachmentId,
        localPath: localPath,
        uploadStatus: AttachmentUploadStatus.pending,
        updatedAt: now,
      );
}

extension AttachmentRowMapper on Attachment {
  AttachmentEntity toEntity() => AttachmentEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        ownerType: ownerType,
        ownerId: ownerId,
        purpose: purpose,
        storagePath: storagePath,
        mimeType: mimeType,
        byteSize: byteSize,
        createdAt: createdAt,
        editedAt: editedAt,
      );
}

extension AttachmentEntityMapper on AttachmentEntity {
  AttachmentsCompanion toInsertCompanion(ActingContext actor) =>
      AttachmentsCompanion.insert(
        id: id,
        orgId: orgId,
        branchId: Value(branchId),
        ownerType: ownerType,
        ownerId: ownerId,
        purpose: purpose,
        mimeType: mimeType,
        byteSize: byteSize,
        createdAt: createdAt,
        editedAt: editedAt,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toSyncPayload() => {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.branchId: branchId,
        SyncPayloadKeys.ownerType: ownerType,
        SyncPayloadKeys.ownerId: ownerId,
        SyncPayloadKeys.purpose: purpose,
        SyncPayloadKeys.mimeType: mimeType,
        SyncPayloadKeys.byteSize: byteSize,
        SyncPayloadKeys.createdAt: createdAt,
        SyncPayloadKeys.editedAt: editedAt,
      };
}

extension LocalAttachmentFileRowMapper on LocalAttachmentFile {
  LocalAttachmentFileEntity toEntity() => LocalAttachmentFileEntity(
        attachmentId: attachmentId,
        localPath: localPath,
        uploadStatus: AttachmentUploadStatus.fromDb(uploadStatus),
        lastError: lastError,
        updatedAt: updatedAt,
      );
}

extension LocalAttachmentFileEntityMapper on LocalAttachmentFileEntity {
  LocalAttachmentFilesCompanion toInsertCompanion() =>
      LocalAttachmentFilesCompanion.insert(
        attachmentId: attachmentId,
        localPath: localPath,
        uploadStatus: uploadStatus.dbValue,
        updatedAt: updatedAt,
      );
}
