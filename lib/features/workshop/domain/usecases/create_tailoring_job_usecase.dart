import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/workshop_job_entities.dart';
import '../params/workshop_job_params.dart';
import '../repositories/workshop_job_repository.dart';

class CreateTailoringJobUseCase {
  const CreateTailoringJobUseCase(this._repository);
  final WorkshopJobRepository _repository;

  Future<Result<TailoringJobEntity>> call(
    ActingContext actor,
    CreateTailoringJobParams params,
  ) =>
      _repository.createTailoringJob(actor, params);
}
