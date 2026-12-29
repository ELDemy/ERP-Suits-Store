import 'package:drift/drift.dart';

import 'catalog_tables.dart';
import 'foundation_tables.dart';
import 'sync_columns.dart';

/// Group C — Customers, Orders, Conflicts & Workshop Jobs.

@TableIndex(name: 'idx_customers_primary_phone', columns: {#primaryPhone})
@TableIndex(name: 'idx_customers_secondary_phone', columns: {#secondaryPhone})
@TableIndex(name: 'idx_customers_name_search', columns: {#nameSearch})
class Customers extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get nameSearch => text()();
  TextColumn get primaryPhone => text()();
  TextColumn get secondaryPhone => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get measurementsJson => text().nullable()();
  BoolColumn get promoConsent => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_orders_branch_created_at', columns: {#branchId, #createdAt})
@TableIndex(name: 'idx_orders_customer_id', columns: {#customerId})
class Orders extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get customerId => text().references(Customers, #id)();
  TextColumn get orderType => text()();
  TextColumn get invoiceNumber => text()();
  TextColumn get paperInvoiceRef => text().nullable()();
  IntColumn get subtotal => integer()();
  TextColumn get discountType => text().nullable()();
  IntColumn get discountValue => integer().nullable()();
  IntColumn get discountAmount => integer().withDefault(const Constant(0))();
  TextColumn get discountReason => text().nullable()();
  IntColumn get totalAmount => integer()();
  TextColumn get status => text()();
  TextColumn get cancelledAt => text().nullable()();
  TextColumn get cancelledBy => text().nullable().references(Employees, #id)();
  TextColumn get cancelReason => text().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {orgId, invoiceNumber},
      ];

  @override
  List<String> get customConstraints => [
        "CHECK (order_type IN ('sale', 'rental', 'service'))",
        "CHECK (discount_type IS NULL OR discount_type IN ('fixed', 'percent'))",
        "CHECK (status IN ('active', 'completed', 'cancelled'))",
      ];
}

@TableIndex(name: 'idx_order_lines_unit_blocked_to', columns: {#physicalUnitId, #blockedTo})
@TableIndex(name: 'idx_order_lines_order_id', columns: {#orderId})
@TableIndex(name: 'idx_order_lines_handover_date', columns: {#handoverDate})
@TableIndex(name: 'idx_order_lines_return_due_date', columns: {#returnDueDate})
@TableIndex(name: 'idx_order_lines_fitting_date', columns: {#fittingDate})
class OrderLines extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get orderId => text().references(Orders, #id)();
  TextColumn get physicalUnitId =>
      text().nullable().references(PhysicalUnits, #id)();
  TextColumn get serviceDescription => text().nullable()();
  IntColumn get unitPrice => integer()();
  IntColumn get securityDeposit => integer().withDefault(const Constant(0))();
  TextColumn get depositChangedBy =>
      text().nullable().references(Employees, #id)();
  TextColumn get depositChangedAt => text().nullable()();
  IntColumn get damageFee => integer().withDefault(const Constant(0))();
  TextColumn get stage => text()();

  // Fitting appointment & actual completion
  TextColumn get fittingDate => text().nullable()();
  TextColumn get fittingTime => text().nullable()();
  TextColumn get fittingDoneAt => text().nullable()();
  TextColumn get fittingBy => text().nullable().references(Employees, #id)();

  // Handover appointment & actual completion
  TextColumn get handoverDate => text().nullable()();
  TextColumn get handoverTime => text().nullable()();
  TextColumn get handoverDoneAt => text().nullable()();
  TextColumn get handoverBy => text().nullable().references(Employees, #id)();

  // Rental return appointment & actual completion
  TextColumn get returnDueDate => text().nullable()();
  TextColumn get returnDueTime => text().nullable()();
  TextColumn get returnDoneAt => text().nullable()();
  TextColumn get returnBy => text().nullable().references(Employees, #id)();

  // Computed blocking interval (no DB overlap exclusion constraint)
  TextColumn get blockedFrom => text().nullable()();
  TextColumn get blockedTo => text().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (stage IN ('booked', 'handed_over', 'returned', 'closed', 'cancelled'))",
      ];
}

class OrderLinePieceChecks extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get orderLineId => text().references(OrderLines, #id)();
  TextColumn get pieceKey => text()();
  TextColumn get pieceLabel => text()();
  TextColumn get handoverState => text().withDefault(const Constant('pending'))();
  TextColumn get returnState => text().withDefault(const Constant('pending'))();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (handover_state IN ('pending', 'ok', 'missing', 'damaged'))",
        "CHECK (return_state IN ('pending', 'ok', 'missing', 'damaged'))",
      ];
}

class UnitConflicts extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get physicalUnitId => text().references(PhysicalUnits, #id)();
  TextColumn get conflictType => text()();
  TextColumn get orderLineAId => text().references(OrderLines, #id)();
  TextColumn get orderLineBId => text().references(OrderLines, #id)();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get resolvedBy => text().nullable().references(Employees, #id)();
  TextColumn get resolvedAt => text().nullable()();
  TextColumn get resolutionNote => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {orgId, orderLineAId, orderLineBId},
      ];

  @override
  List<String> get customConstraints => [
        "CHECK (conflict_type IN ('rental_overlap', 'double_sale', 'rent_vs_sale'))",
        "CHECK (status IN ('open', 'resolved'))",
        'CHECK (order_line_a_id < order_line_b_id)',
      ];
}

@TableIndex(name: 'idx_tailoring_jobs_order_line_id', columns: {#orderLineId})
@TableIndex(name: 'idx_tailoring_jobs_send_date', columns: {#sendDate})
@TableIndex(name: 'idx_tailoring_jobs_expected_return_date', columns: {#expectedReturnDate})
class TailoringJobs extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get orderLineId => text().nullable().references(OrderLines, #id)();
  TextColumn get physicalUnitId =>
      text().nullable().references(PhysicalUnits, #id)();
  TextColumn get customerId => text().nullable().references(Customers, #id)();
  TextColumn get itemDescription => text().nullable()();
  TextColumn get tailorName => text().nullable()();
  TextColumn get measurementsJson => text().nullable()();
  TextColumn get alterationNotes => text().nullable()();
  TextColumn get sendDate => text().nullable()();
  TextColumn get sendDoneAt => text().nullable()();
  TextColumn get expectedReturnDate => text().nullable()();
  TextColumn get returnDoneAt => text().nullable()();
  IntColumn get cost => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_laundry_jobs_order_line_id', columns: {#orderLineId})
@TableIndex(name: 'idx_laundry_jobs_send_date', columns: {#sendDate})
@TableIndex(name: 'idx_laundry_jobs_expected_return_date', columns: {#expectedReturnDate})
class LaundryJobs extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get orderLineId => text().nullable().references(OrderLines, #id)();
  TextColumn get physicalUnitId =>
      text().nullable().references(PhysicalUnits, #id)();
  TextColumn get customerId => text().nullable().references(Customers, #id)();
  TextColumn get itemDescription => text().nullable()();
  TextColumn get laundryName => text().nullable()();
  TextColumn get phase => text()();
  TextColumn get sendDate => text().nullable()();
  TextColumn get sendDoneAt => text().nullable()();
  TextColumn get expectedReturnDate => text().nullable()();
  TextColumn get returnDoneAt => text().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (phase IN ('pre_pickup', 'post_return', 'standalone'))",
      ];
}
