import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/workshop_job_entities.dart';

abstract interface class WorkshopJobLocalDataSource {
  Future<TailoringJobEntity> insertTailoringJob(
    TailoringJobEntity job, {
    required ActingContext actor,
    required String now,
  });
  Future<TailoringJobEntity?> findTailoringJobById({
    required String orgId,
    required String id,
  });
  Future<void> markTailoringReturned({
    required String jobId,
    required ActingContext actor,
    required String now,
  });
  Future<LaundryJobEntity> insertLaundryJob(
    LaundryJobEntity job, {
    required ActingContext actor,
    required String now,
  });
  Future<LaundryJobEntity?> findLaundryJobById({
    required String orgId,
    required String id,
  });
  Future<void> markLaundryReturned({
    required String jobId,
    required ActingContext actor,
    required String now,
  });
}
