// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_dao.dart';

// ignore_for_file: type=lint
mixin _$OrderDaoMixin on DatabaseAccessor<AppDatabase> {
  $BranchesTable get branches => attachedDatabase.branches;
  $CustomersTable get customers => attachedDatabase.customers;
  $RolesTable get roles => attachedDatabase.roles;
  $EmployeesTable get employees => attachedDatabase.employees;
  $OrdersTable get orders => attachedDatabase.orders;
  $ProductCategoriesTable get productCategories =>
      attachedDatabase.productCategories;
  $ProductsTable get products => attachedDatabase.products;
  $ProductVariantsTable get productVariants => attachedDatabase.productVariants;
  $PhysicalUnitsTable get physicalUnits => attachedDatabase.physicalUnits;
  $OrderLinesTable get orderLines => attachedDatabase.orderLines;
  $OrderLinePieceChecksTable get orderLinePieceChecks =>
      attachedDatabase.orderLinePieceChecks;
  $StockMovementsTable get stockMovements => attachedDatabase.stockMovements;
  $TailoringJobsTable get tailoringJobs => attachedDatabase.tailoringJobs;
  $LaundryJobsTable get laundryJobs => attachedDatabase.laundryJobs;
  OrderDaoManager get managers => OrderDaoManager(this);
}

class OrderDaoManager {
  final _$OrderDaoMixin _db;
  OrderDaoManager(this._db);
  $$BranchesTableTableManager get branches =>
      $$BranchesTableTableManager(_db.attachedDatabase, _db.branches);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db.attachedDatabase, _db.customers);
  $$RolesTableTableManager get roles =>
      $$RolesTableTableManager(_db.attachedDatabase, _db.roles);
  $$EmployeesTableTableManager get employees =>
      $$EmployeesTableTableManager(_db.attachedDatabase, _db.employees);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db.attachedDatabase, _db.orders);
  $$ProductCategoriesTableTableManager get productCategories =>
      $$ProductCategoriesTableTableManager(
        _db.attachedDatabase,
        _db.productCategories,
      );
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
  $$ProductVariantsTableTableManager get productVariants =>
      $$ProductVariantsTableTableManager(
        _db.attachedDatabase,
        _db.productVariants,
      );
  $$PhysicalUnitsTableTableManager get physicalUnits =>
      $$PhysicalUnitsTableTableManager(_db.attachedDatabase, _db.physicalUnits);
  $$OrderLinesTableTableManager get orderLines =>
      $$OrderLinesTableTableManager(_db.attachedDatabase, _db.orderLines);
  $$OrderLinePieceChecksTableTableManager get orderLinePieceChecks =>
      $$OrderLinePieceChecksTableTableManager(
        _db.attachedDatabase,
        _db.orderLinePieceChecks,
      );
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(
        _db.attachedDatabase,
        _db.stockMovements,
      );
  $$TailoringJobsTableTableManager get tailoringJobs =>
      $$TailoringJobsTableTableManager(_db.attachedDatabase, _db.tailoringJobs);
  $$LaundryJobsTableTableManager get laundryJobs =>
      $$LaundryJobsTableTableManager(_db.attachedDatabase, _db.laundryJobs);
}
