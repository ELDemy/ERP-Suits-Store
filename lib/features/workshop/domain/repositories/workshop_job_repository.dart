import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/workshop_job_entities.dart';
import '../params/workshop_job_params.dart';

abstract interface class WorkshopJobRepository {
  Future<Result<TailoringJobEntity>> createTailoringJob(
    ActingContext actor,
    CreateTailoringJobParams params,
  );

  Future<Result<void>> markTailoringReturned({
    required ActingContext actor,
    required String jobId,
  });

  Future<Result<LaundryJobEntity>> createLaundryJob(
    ActingContext actor,
    CreateLaundryJobParams params,
  );

  Future<Result<void>> markLaundryReturned({
    required ActingContext actor,
    required String jobId,
  });
}
