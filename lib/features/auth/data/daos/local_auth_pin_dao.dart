import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/finance_and_local_tables.dart';
import '../../../../core/database/tables/foundation_tables.dart';

part 'local_auth_pin_dao.g.dart';

@DriftAccessor(tables: [LocalAuthPins, Employees, LocalSyncState])
class LocalAuthPinDao extends DatabaseAccessor<AppDatabase>
    with _$LocalAuthPinDaoMixin {
  LocalAuthPinDao(super.db);

  Future<LocalAuthPin?> findPin({
    required String employeeId,
    required String deviceId,
  }) =>
      (select(localAuthPins)
            ..where(
              (t) =>
                  t.employeeId.equals(employeeId) &
                  t.deviceId.equals(deviceId),
            ))
          .getSingleOrNull();

  Future<void> upsertPin(LocalAuthPinsCompanion pin) =>
      into(localAuthPins).insertOnConflictUpdate(pin);

  Future<void> updateEmployeePinIfPresent({
    required String orgId,
    required String employeeId,
    required String? pinHash,
    required String? pinSalt,
    required String editedAtIso,
  }) =>
      (update(employees)
            ..where(
              (t) => t.orgId.equals(orgId) & t.id.equals(employeeId),
            ))
          .write(
        EmployeesCompanion(
          pinHash: Value(pinHash),
          pinSalt: Value(pinSalt),
          editedAt: Value(editedAtIso),
        ),
      );

  Future<Employee?> findEmployeeRowById(String employeeId) =>
      (select(employees)
            ..where((t) => t.id.equals(employeeId) & t.archivedAt.isNull())
            ..limit(1))
          .getSingleOrNull();

  Future<Employee?> findEmployeeByUsername(String normalizedUsername) =>
      (select(employees)
            ..where(
              (t) =>
                  t.username.lower().equals(normalizedUsername) &
                  t.isActive.equals(true) &
                  t.archivedAt.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<Employee?> findEmployeeByAuthUserId(String authUserId) =>
      (select(employees)
            ..where(
              (t) =>
                  t.authUserId.equals(authUserId) &
                  t.isActive.equals(true) &
                  t.archivedAt.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<LocalSyncStateData?> findSyncState(String orgId) =>
      (select(localSyncState)..where((t) => t.orgId.equals(orgId)))
          .getSingleOrNull();
}

