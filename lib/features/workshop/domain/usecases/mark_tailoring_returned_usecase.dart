import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../repositories/workshop_job_repository.dart';

class MarkTailoringReturnedUseCase {
  const MarkTailoringReturnedUseCase(this._repository);
  final WorkshopJobRepository _repository;

  Future<Result<void>> call({
    required ActingContext actor,
    required String jobId,
  }) =>
      _repository.markTailoringReturned(actor: actor, jobId: jobId);
}

