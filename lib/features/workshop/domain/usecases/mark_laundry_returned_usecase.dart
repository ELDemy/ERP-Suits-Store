import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../repositories/workshop_job_repository.dart';

class MarkLaundryReturnedUseCase {
  const MarkLaundryReturnedUseCase(this._repository);
  final WorkshopJobRepository _repository;

  Future<Result<void>> call({
    required ActingContext actor,
    required String jobId,
  }) =>
      _repository.markLaundryReturned(actor: actor, jobId: jobId);
}

