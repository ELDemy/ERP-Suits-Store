import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/params/attachment_params.dart';
import '../daos/attachment_dao.dart';
import '../mappers/attachment_mapper.dart';
import 'attachment_local_datasource.dart';

final class AttachmentLocalDataSourceImpl implements AttachmentLocalDataSource {
  const AttachmentLocalDataSourceImpl(this._dao);

  final AttachmentDao _dao;

  @override
  Future<AttachmentEntity> insert({
    required AttachmentEntity metadata,
    required LocalAttachmentFileEntity localFile,
    required ActingContext actor,
  }) async {
    await _dao.insertMetadata(metadata.toInsertCompanion(actor));
    await _dao.insertLocalFile(localFile.toInsertCompanion());
    return (await _dao.getMetadataById(metadata.id)).toEntity();
  }

  @override
  Future<List<LocalAttachmentFileEntity>> getPendingUploads() async =>
      (await _dao.getPendingOrFailedUploads())
          .map((row) => row.toEntity())
          .toList();

  @override
  Future<void> updateUploadStatus(
    UpdateAttachmentUploadStatusParams params,
  ) async {
    await _dao.updateLocalFileById(
      params.attachmentId,
      LocalAttachmentFilesCompanion(
        uploadStatus: Value(params.status.dbValue),
        lastError: Value(params.lastError),
        updatedAt: Value(params.updatedAtIso),
      ),
    );
    if (params.storagePath != null) {
      await _dao.updateMetadataById(
        params.attachmentId,
        AttachmentsCompanion(
          storagePath: Value(params.storagePath),
          editedAt: Value(params.updatedAtIso),
        ),
      );
    }
  }
}

