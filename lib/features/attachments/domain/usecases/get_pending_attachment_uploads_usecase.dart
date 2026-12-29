import '../../../../core/errors/result.dart';
import '../entities/attachment_entity.dart';
import '../repositories/attachment_repository.dart';

class GetPendingAttachmentUploadsUseCase {
  const GetPendingAttachmentUploadsUseCase(this._repository);
  final AttachmentRepository _repository;

  Future<Result<List<LocalAttachmentFileEntity>>> call() =>
      _repository.getPendingUploads();
}

