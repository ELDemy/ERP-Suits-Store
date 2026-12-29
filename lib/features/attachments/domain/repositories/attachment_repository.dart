import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/attachment_entity.dart';
import '../params/attachment_params.dart';

abstract interface class AttachmentRepository {
  Future<Result<AttachmentEntity>> recordAttachment(
    ActingContext actor,
    RecordAttachmentParams params,
  );

  Future<Result<List<LocalAttachmentFileEntity>>> getPendingUploads();

  Future<Result<void>> updateUploadStatus(
    UpdateAttachmentUploadStatusParams params,
  );
}
