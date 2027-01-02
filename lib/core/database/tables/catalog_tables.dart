import 'package:drift/drift.dart';

import 'foundation_tables.dart';
import 'order_tables.dart';
import 'sync_columns.dart';

/// Group B — Catalog, Physical Units & Stock Audit.

class ProductCategories extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get nameAr => text()();
  TextColumn get nameEn => text()();
  TextColumn get codePrefix => text()();
  TextColumn get pieceChecklistJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get fieldDefinitionsJson =>
      text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {orgId, codePrefix},
      ];
}

@TableIndex(name: 'idx_product_colors_org_name_search', columns: {#orgId, #nameSearch})
class ProductColors extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get nameSearch => text()();
  TextColumn get code => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {orgId, nameSearch},
      ];
}

@TableIndex(name: 'idx_products_name_search', columns: {#nameSearch})
@TableIndex(name: 'idx_products_category_id', columns: {#categoryId})
class Products extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get categoryId => text().references(ProductCategories, #id)();
  TextColumn get name => text()();
  TextColumn get nameSearch => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get description => text().nullable()();
  BoolColumn get isRentable => boolean().withDefault(const Constant(false))();
  IntColumn get purchasePrice => integer().withDefault(const Constant(0))();
  IntColumn get wholesalePrice => integer().nullable()();
  IntColumn get salePrice => integer().withDefault(const Constant(0))();
  IntColumn get rentalPrice => integer().nullable()();
  IntColumn get defaultDeposit => integer().nullable()();
  TextColumn get pieceChecklistOverrideJson => text().nullable()();
  TextColumn get customAttributesJson =>
      text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}

class ProductVariants extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get color => text()();
  TextColumn get size => text()();
  TextColumn get sku => text().nullable()();
  IntColumn get lowStockThreshold => integer().nullable()();
  TextColumn get customAttributesJson =>
      text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Individually barcoded suits and accessories.
///
/// PostgreSQL enforces hard `UNIQUE (org_id, barcode)` with fixed-width
/// `{CAT}-{VARIANT}{DD}{SSSSS}` auto-barcodes (rule #11). Locally, SQLite
/// keeps a non-unique index paired with application-level uniqueness checks.
@TableIndex(name: 'idx_physical_units_variant_status', columns: {#variantId, #status})
@TableIndex(name: 'idx_physical_units_barcode', columns: {#barcode})
@TableIndex(name: 'idx_physical_units_org_barcode', columns: {#orgId, #barcode})
class PhysicalUnits extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get variantId => text().references(ProductVariants, #id)();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get barcode => text()();
  TextColumn get status => text()();
  TextColumn get conditionNote => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (status IN ('available', 'sold', 'retired', 'lost', 'damaged_out_of_service'))",
      ];
}

class StockMovements extends Table with TenantSyncColumns {
  TextColumn get id => text()();
  TextColumn get branchId => text().references(Branches, #id)();
  TextColumn get physicalUnitId => text().references(PhysicalUnits, #id)();
  TextColumn get reason => text()();
  TextColumn get orderLineId => text().nullable().references(OrderLines, #id)();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (reason IN ('purchase_receipt', 'sale', 'sale_cancel_restore', 'adjustment', 'retired', 'lost', 'damage_writeoff'))",
      ];
}
