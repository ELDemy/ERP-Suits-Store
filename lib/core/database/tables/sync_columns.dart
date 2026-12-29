import 'package:drift/drift.dart';

/// Audit and LWW sync columns shared by all synced tables.
///
/// `organizations` mixes this in directly (using `id` as the org key).
/// Every tenant-owned synced table mixes in [TenantSyncColumns] which adds `orgId`.
mixin SyncAuditColumns on Table {
  TextColumn get createdAt => text()();
  TextColumn get editedAt => text()();
  TextColumn get archivedAt => text().nullable()();
  IntColumn get syncSeq => integer().withDefault(const Constant(0))();
  TextColumn get createdBy => text().nullable()();
  TextColumn get updatedBy => text().nullable()();
  TextColumn get deviceId => text().nullable()();
}

/// Standard sync columns for every tenant-scoped synced table.
mixin TenantSyncColumns on Table {
  TextColumn get orgId => text()();
  TextColumn get createdAt => text()();
  TextColumn get editedAt => text()();
  TextColumn get archivedAt => text().nullable()();
  IntColumn get syncSeq => integer().withDefault(const Constant(0))();
  TextColumn get createdBy => text().nullable()();
  TextColumn get updatedBy => text().nullable()();
  TextColumn get deviceId => text().nullable()();
}
