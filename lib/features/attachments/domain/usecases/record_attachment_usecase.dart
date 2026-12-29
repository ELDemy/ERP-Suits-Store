import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/attachment_entity.dart';
import '../params/attachment_params.dart';
import '../repositories/attachment_repository.dart';

class RecordAttachmentUseCase {
  const RecordAttachmentUseCase(this._repository);
  final AttachmentRepository _repository;

  Future<Result<AttachmentEntity>> call(
    ActingContext actor,
    RecordAttachmentParams params,
  ) =>
      _repository.recordAttachment(actor, params);
}
