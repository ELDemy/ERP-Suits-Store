import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/params/attachment_params.dart';

abstract interface class AttachmentLocalDataSource {
  Future<AttachmentEntity> insert({
    required AttachmentEntity metadata,
    required LocalAttachmentFileEntity localFile,
    required ActingContext actor,
  });
  Future<List<LocalAttachmentFileEntity>> getPendingUploads();
  Future<void> updateUploadStatus(UpdateAttachmentUploadStatusParams params);
}
