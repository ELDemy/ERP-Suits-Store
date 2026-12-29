import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/finance_and_local_tables.dart';
import '../../../../core/domain/erp_enums.dart';

part 'attachment_dao.g.dart';

@DriftAccessor(tables: [Attachments, LocalAttachmentFiles])
class AttachmentDao extends DatabaseAccessor<AppDatabase>
    with _$AttachmentDaoMixin {
  AttachmentDao(super.db);

  Future<void> insertMetadata(AttachmentsCompanion companion) =>
      into(attachments).insert(companion);

  Future<Attachment> getMetadataById(String id) =>
      (select(attachments)..where((t) => t.id.equals(id))).getSingle();

  Future<void> updateMetadataById(
    String id,
    AttachmentsCompanion companion,
  ) =>
      (update(attachments)..where((t) => t.id.equals(id))).write(companion);

  Future<void> insertLocalFile(LocalAttachmentFilesCompanion companion) =>
      into(localAttachmentFiles).insert(companion);

  Future<List<LocalAttachmentFile>> getPendingOrFailedUploads() =>
      (select(localAttachmentFiles)
            ..where(
              (t) => t.uploadStatus.isIn([
                AttachmentUploadStatus.pending.dbValue,
                AttachmentUploadStatus.failed.dbValue,
              ]),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.updatedAt)]))
          .get();

  Future<void> updateLocalFileById(
    String attachmentId,
    LocalAttachmentFilesCompanion companion,
  ) =>
      (update(localAttachmentFiles)
            ..where((t) => t.attachmentId.equals(attachmentId)))
          .write(companion);
}

