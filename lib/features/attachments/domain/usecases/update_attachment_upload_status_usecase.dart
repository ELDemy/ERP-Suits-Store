import '../../../../core/errors/result.dart';
import '../params/attachment_params.dart';
import '../repositories/attachment_repository.dart';

class UpdateAttachmentUploadStatusUseCase {
  const UpdateAttachmentUploadStatusUseCase(this._repository);
  final AttachmentRepository _repository;

  Future<Result<void>> call(UpdateAttachmentUploadStatusParams params) =>
      _repository.updateUploadStatus(params);
}
