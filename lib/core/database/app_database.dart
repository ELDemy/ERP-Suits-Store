import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/attachments/data/daos/attachment_dao.dart';
import '../../features/auth/data/daos/local_auth_pin_dao.dart';
import '../../features/cashbox/data/daos/cash_session_dao.dart';
import '../../features/catalog/data/daos/catalog_dao.dart';
import '../../features/customers/data/daos/customer_dao.dart';
import '../../features/orders/data/daos/order_dao.dart';
import '../../features/payments/data/daos/payment_dao.dart';
import '../../features/workshop/data/daos/workshop_job_dao.dart';
import 'tables/catalog_tables.dart';
import 'tables/finance_and_local_tables.dart';
import 'tables/foundation_tables.dart';
import 'tables/order_tables.dart';

part 'app_database.g.dart';

/// Local SQLite database (Drift) implementing all 26 local tables from
/// docs/architecture/DATABASE_SCHEMA.md (22 synced + 4 device-only).
@DriftDatabase(
  tables: [
    // Group A — Foundation, Tenancy, Devices & Access
    Organizations,
    Branches,
    Devices,
    Roles,
    RolePermissions,
    Employees,
    EmployeePermissionOverrides,
    // Group B — Catalog, Physical Units & Stock Audit
    ProductCategories,
    ProductColors,
    Products,
    ProductVariants,
    PhysicalUnits,
    StockMovements,
    // Group C — Customers, Orders, Conflicts & Workshop Jobs
    Customers,
    Orders,
    OrderLines,
    OrderLinePieceChecks,
    UnitConflicts,
    TailoringJobs,
    LaundryJobs,
    // Group D — Cashbox, Payments & Attachments
    CashSessions,
    Payments,
    Attachments,
    // Group E — Device-only tables
    LocalOutboxOps,
    LocalSyncState,
    LocalAttachmentFiles,
    LocalAuthPins,
  ],
  daos: [
    CustomerDao,
    CatalogDao,
    PaymentDao,
    OrderDao,
    CashSessionDao,
    WorkshopJobDao,
    AttachmentDao,
    LocalAuthPinDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Creates an isolated in-memory database for unit tests.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(employees, employees.username);
          }
          if (from < 4) {
            // Drop legacy PIN columns from local employees (v3 -> v4) using
            // TableMigration so older Android SQLite versions are supported.
            // Ignore v3's intermediate pin_hash/pin_salt additions when
            // upgrading straight from v1/v2.
            await m.alterTable(TableMigration(employees));
            // Clear legacy 4-6 digit PIN hashes so they can never be mistaken
            // for offline password verifiers.
            await delete(localAuthPins).go();
          }
          if (from < 5) {
            await m.createTable(productColors);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(directory.path, 'database'));
    if (!await dbDir.exists()) {
      await dbDir.create(recursive: true);
    }
    final file = File(p.join(dbDir.path, 'five_star_erp.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
