import 'package:drift/drift.dart';

import 'sync_columns.dart';

/// Group A — Foundation, Tenancy, Devices & Access.

class Organizations extends Table with SyncAuditColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get logoPath => text().nullable()();
  TextColumn get paletteJson => text().nullable()();
  TextColumn get defaultLocale => text().withDefault(const Constant('ar'))();
  TextColumn get currencyCode => text().withDefault(const Constant('EGP'))();
  TextColumn get settingsJson => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Branches extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  IntColumn get branchNum => integer()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get address => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {orgId, branchNum},
      ];
}

/// Server-assigned once online; cached locally for offline invoice/barcode codes.
class Devices extends Table {
  TextColumn get id => text()();
  TextColumn get orgId => text()();
  IntColumn get deviceNum => integer()();
  TextColumn get name => text()();
  TextColumn get platform => text()();
  BoolColumn get isRevoked => boolean().withDefault(const Constant(false))();
  TextColumn get registeredAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {orgId, deviceNum},
      ];

  @override
  List<String> get customConstraints => [
        "CHECK (platform IN ('windows', 'android'))",
      ];
}

class Roles extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get nameAr => text()();
  TextColumn get nameEn => text()();
  IntColumn get maxDiscountPercent => integer().nullable()();
  BoolColumn get isSystemDefault =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (max_discount_percent IS NULL OR (max_discount_percent >= 0 AND max_discount_percent <= 100))',
      ];
}

class RolePermissions extends Table with TenantSyncColumns {
  TextColumn get roleId => text().references(Roles, #id)();
  TextColumn get permissionKey => text()();

  @override
  Set<Column> get primaryKey => {roleId, permissionKey};
}

class Employees extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get authUserId => text().nullable().unique()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get roleId => text().references(Roles, #id)();
  TextColumn get name => text()();
  TextColumn get username => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get pinHash => text().nullable()();
  TextColumn get pinSalt => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Reserved for future per-employee overrides (no v1 UI).
class EmployeePermissionOverrides extends Table with TenantSyncColumns {
  TextColumn get employeeId => text().references(Employees, #id)();
  TextColumn get permissionKey => text()();
  BoolColumn get allowed => boolean()();

  @override
  Set<Column> get primaryKey => {employeeId, permissionKey};
}
