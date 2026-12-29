// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workshop_job_dao.dart';

// ignore_for_file: type=lint
mixin _$WorkshopJobDaoMixin on DatabaseAccessor<AppDatabase> {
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
  $TailoringJobsTable get tailoringJobs => attachedDatabase.tailoringJobs;
  $LaundryJobsTable get laundryJobs => attachedDatabase.laundryJobs;
  WorkshopJobDaoManager get managers => WorkshopJobDaoManager(this);
}

class WorkshopJobDaoManager {
  final _$WorkshopJobDaoMixin _db;
  WorkshopJobDaoManager(this._db);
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
  $$TailoringJobsTableTableManager get tailoringJobs =>
      $$TailoringJobsTableTableManager(_db.attachedDatabase, _db.tailoringJobs);
  $$LaundryJobsTableTableManager get laundryJobs =>
      $$LaundryJobsTableTableManager(_db.attachedDatabase, _db.laundryJobs);
}
