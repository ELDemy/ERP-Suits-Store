// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_auth_pin_dao.dart';

// ignore_for_file: type=lint
mixin _$LocalAuthPinDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalAuthPinsTable get localAuthPins => attachedDatabase.localAuthPins;
  $BranchesTable get branches => attachedDatabase.branches;
  $RolesTable get roles => attachedDatabase.roles;
  $EmployeesTable get employees => attachedDatabase.employees;
  $LocalSyncStateTable get localSyncState => attachedDatabase.localSyncState;
  LocalAuthPinDaoManager get managers => LocalAuthPinDaoManager(this);
}

class LocalAuthPinDaoManager {
  final _$LocalAuthPinDaoMixin _db;
  LocalAuthPinDaoManager(this._db);
  $$LocalAuthPinsTableTableManager get localAuthPins =>
      $$LocalAuthPinsTableTableManager(_db.attachedDatabase, _db.localAuthPins);
  $$BranchesTableTableManager get branches =>
      $$BranchesTableTableManager(_db.attachedDatabase, _db.branches);
  $$RolesTableTableManager get roles =>
      $$RolesTableTableManager(_db.attachedDatabase, _db.roles);
  $$EmployeesTableTableManager get employees =>
      $$EmployeesTableTableManager(_db.attachedDatabase, _db.employees);
  $$LocalSyncStateTableTableManager get localSyncState =>
      $$LocalSyncStateTableTableManager(
        _db.attachedDatabase,
        _db.localSyncState,
      );
}
