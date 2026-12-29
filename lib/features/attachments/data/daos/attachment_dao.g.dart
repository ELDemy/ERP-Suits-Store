// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attachment_dao.dart';

// ignore_for_file: type=lint
mixin _$AttachmentDaoMixin on DatabaseAccessor<AppDatabase> {
  $BranchesTable get branches => attachedDatabase.branches;
  $AttachmentsTable get attachments => attachedDatabase.attachments;
  $LocalAttachmentFilesTable get localAttachmentFiles =>
      attachedDatabase.localAttachmentFiles;
  AttachmentDaoManager get managers => AttachmentDaoManager(this);
}

class AttachmentDaoManager {
  final _$AttachmentDaoMixin _db;
  AttachmentDaoManager(this._db);
  $$BranchesTableTableManager get branches =>
      $$BranchesTableTableManager(_db.attachedDatabase, _db.branches);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db.attachedDatabase, _db.attachments);
  $$LocalAttachmentFilesTableTableManager get localAttachmentFiles =>
      $$LocalAttachmentFilesTableTableManager(
        _db.attachedDatabase,
        _db.localAttachmentFiles,
      );
}
