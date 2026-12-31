import 'package:drift/drift.dart';

import 'foundation_tables.dart';
import 'order_tables.dart';
import 'sync_columns.dart';

/// Group D — Cashbox, Payments & Attachments (synced).

class CashSessions extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get employeeId => text().references(Employees, #id)();
  TextColumn get openedAt => text()();
  TextColumn get closedAt => text().nullable()();
  IntColumn get openingCash => integer().withDefault(const Constant(0))();
  IntColumn get expectedCash => integer().nullable()();
  IntColumn get actualCash => integer().nullable()();
  IntColumn get diffAmount => integer().nullable()();
  TextColumn get status => text()();
  TextColumn get diffApprovedBy =>
      text().nullable().references(Employees, #id)();
  TextColumn get diffApprovedAt => text().nullable()();
  TextColumn get diffNote => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (status IN ('open', 'closed'))",
      ];
}

@TableIndex(name: 'idx_payments_order_id', columns: {#orderId})
@TableIndex(name: 'idx_payments_cash_session_id', columns: {#cashSessionId})
class Payments extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get orderId => text().references(Orders, #id)();
  TextColumn get orderLineId => text().nullable().references(OrderLines, #id)();
  TextColumn get cashSessionId =>
      text().nullable().references(CashSessions, #id)();
  TextColumn get kind => text()();
  TextColumn get method => text()();
  IntColumn get amount => integer()();
  BoolColumn get isReversal => boolean().withDefault(const Constant(false))();
  TextColumn get reversesPaymentId => text().nullable()();
  TextColumn get reference => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get recordedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (kind IN ('payment', 'advance', 'deposit_in', 'damage_deduction', 'deposit_refund', 'refund'))",
        "CHECK (method IN ('cash', 'vodafone_cash', 'instapay', 'bank', 'deposit_applied'))",
        'CHECK (amount > 0)',
        "CHECK (kind NOT IN ('deposit_in', 'damage_deduction', 'deposit_refund') OR order_line_id IS NOT NULL)",
      ];
}

/// Synced metadata only. Local file paths & upload queue live in [LocalAttachmentFiles].
class Attachments extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().nullable().references(Branches, #id)();
  TextColumn get ownerType => text()();
  TextColumn get ownerId => text()();
  TextColumn get purpose => text()();
  TextColumn get storagePath => text().nullable()();
  TextColumn get mimeType => text()();
  IntColumn get byteSize => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Group E — Device-only tables (never synced).

class LocalOutboxOps extends Table {
  TextColumn get operationId => text()();
  IntColumn get seqOrder => integer()();
  TextColumn get rpcName => text()();
  TextColumn get payloadJson => text()();
  TextColumn get writesJson => text()();
  TextColumn get needsJson => text()();
  TextColumn get status => text()();
  TextColumn get lastError => text().nullable()();
  TextColumn get employeeId => text()();
  TextColumn get branchId => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {operationId};

  @override
  List<String> get customConstraints => [
        "CHECK (status IN ('pending', 'syncing', 'failed', 'done'))",
      ];
}

class LocalSyncState extends Table {
  TextColumn get orgId => text()();
  TextColumn get deviceId => text()();
  IntColumn get deviceNum => integer()();
  IntColumn get lastPulledSeq => integer().withDefault(const Constant(0))();
  TextColumn get lastSyncedAt => text().nullable()();
  IntColumn get invoiceSeq => integer().withDefault(const Constant(0))();
  TextColumn get barcodeSeqsJson => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {orgId};
}

class LocalAttachmentFiles extends Table {
  TextColumn get attachmentId => text()();
  TextColumn get localPath => text()();
  TextColumn get uploadStatus => text()();
  TextColumn get lastError => text().nullable()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {attachmentId};

  @override
  List<String> get customConstraints => [
        "CHECK (upload_status IN ('pending', 'uploading', 'uploaded', 'failed'))",
      ];
}

/// Device-only one-way PBKDF2-HMAC-SHA256 offline password verifier hashes
/// (never plaintext, never decryptable, never synced).
class LocalAuthPins extends Table {
  TextColumn get employeeId => text()();
  TextColumn get deviceId => text()();
  TextColumn get pinHash => text()();
  TextColumn get salt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {employeeId, deviceId};
}
