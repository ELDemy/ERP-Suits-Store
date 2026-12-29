import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/order_tables.dart';

part 'workshop_job_dao.g.dart';

@DriftAccessor(tables: [TailoringJobs, LaundryJobs])
class WorkshopJobDao extends DatabaseAccessor<AppDatabase>
    with _$WorkshopJobDaoMixin {
  WorkshopJobDao(super.db);

  Future<void> insertTailoringJob(TailoringJobsCompanion companion) =>
      into(tailoringJobs).insert(companion);

  Future<TailoringJob> getTailoringJobById(String id) =>
      (select(tailoringJobs)..where((t) => t.id.equals(id))).getSingle();

  Future<TailoringJob?> findTailoringJobById({
    required String orgId,
    required String id,
  }) =>
      (select(tailoringJobs)
            ..where((t) => t.id.equals(id) & t.orgId.equals(orgId)))
          .getSingleOrNull();

  Future<void> updateTailoringJobById(
    String id,
    TailoringJobsCompanion companion,
  ) =>
      (update(tailoringJobs)..where((t) => t.id.equals(id))).write(companion);

  Future<void> insertLaundryJob(LaundryJobsCompanion companion) =>
      into(laundryJobs).insert(companion);

  Future<LaundryJob> getLaundryJobById(String id) =>
      (select(laundryJobs)..where((t) => t.id.equals(id))).getSingle();

  Future<LaundryJob?> findLaundryJobById({
    required String orgId,
    required String id,
  }) =>
      (select(laundryJobs)
            ..where((t) => t.id.equals(id) & t.orgId.equals(orgId)))
          .getSingleOrNull();

  Future<void> updateLaundryJobById(
    String id,
    LaundryJobsCompanion companion,
  ) =>
      (update(laundryJobs)..where((t) => t.id.equals(id))).write(companion);
}

