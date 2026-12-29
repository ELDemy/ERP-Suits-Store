// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_session_dao.dart';

// ignore_for_file: type=lint
mixin _$CashSessionDaoMixin on DatabaseAccessor<AppDatabase> {
  $BranchesTable get branches => attachedDatabase.branches;
  $RolesTable get roles => attachedDatabase.roles;
  $EmployeesTable get employees => attachedDatabase.employees;
  $CashSessionsTable get cashSessions => attachedDatabase.cashSessions;
  $CustomersTable get customers => attachedDatabase.customers;
  $OrdersTable get orders => attachedDatabase.orders;
  $ProductCategoriesTable get productCategories =>
      attachedDatabase.productCategories;
  $ProductsTable get products => attachedDatabase.products;
  $ProductVariantsTable get productVariants => attachedDatabase.productVariants;
  $PhysicalUnitsTable get physicalUnits => attachedDatabase.physicalUnits;
  $OrderLinesTable get orderLines => attachedDatabase.orderLines;
  $PaymentsTable get payments => attachedDatabase.payments;
  CashSessionDaoManager get managers => CashSessionDaoManager(this);
}

class CashSessionDaoManager {
  final _$CashSessionDaoMixin _db;
  CashSessionDaoManager(this._db);
  $$BranchesTableTableManager get branches =>
      $$BranchesTableTableManager(_db.attachedDatabase, _db.branches);
  $$RolesTableTableManager get roles =>
      $$RolesTableTableManager(_db.attachedDatabase, _db.roles);
  $$EmployeesTableTableManager get employees =>
      $$EmployeesTableTableManager(_db.attachedDatabase, _db.employees);
  $$CashSessionsTableTableManager get cashSessions =>
      $$CashSessionsTableTableManager(_db.attachedDatabase, _db.cashSessions);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db.attachedDatabase, _db.customers);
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
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db.attachedDatabase, _db.payments);
}
