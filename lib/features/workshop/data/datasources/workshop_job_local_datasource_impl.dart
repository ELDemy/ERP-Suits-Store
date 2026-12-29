import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/workshop_job_entities.dart';
import '../daos/workshop_job_dao.dart';
import '../mappers/workshop_job_mapper.dart';
import 'workshop_job_local_datasource.dart';

final class WorkshopJobLocalDataSourceImpl
    implements WorkshopJobLocalDataSource {
  const WorkshopJobLocalDataSourceImpl(this._dao);

  final WorkshopJobDao _dao;

  @override
  Future<TailoringJobEntity> insertTailoringJob(
    TailoringJobEntity job, {
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.insertTailoringJob(
      job.toInsertCompanion(actor: actor, now: now),
    );
    return (await _dao.getTailoringJobById(job.id)).toEntity();
  }

  @override
  Future<TailoringJobEntity?> findTailoringJobById({
    required String orgId,
    required String id,
  }) async =>
      (await _dao.findTailoringJobById(orgId: orgId, id: id))?.toEntity();

  @override
  Future<void> markTailoringReturned({
    required String jobId,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateTailoringJobById(
        jobId,
        TailoringJobsCompanion(
          returnDoneAt: Value(now),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<LaundryJobEntity> insertLaundryJob(
    LaundryJobEntity job, {
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.insertLaundryJob(job.toInsertCompanion(actor: actor, now: now));
    return (await _dao.getLaundryJobById(job.id)).toEntity();
  }

  @override
  Future<LaundryJobEntity?> findLaundryJobById({
    required String orgId,
    required String id,
  }) async =>
      (await _dao.findLaundryJobById(orgId: orgId, id: id))?.toEntity();

  @override
  Future<void> markLaundryReturned({
    required String jobId,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateLaundryJobById(
        jobId,
        LaundryJobsCompanion(
          returnDoneAt: Value(now),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );
}

