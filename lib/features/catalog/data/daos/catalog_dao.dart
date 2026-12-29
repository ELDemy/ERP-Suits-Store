import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/catalog_tables.dart';
import '../../../../core/domain/erp_enums.dart';

part 'catalog_dao.g.dart';

@DriftAccessor(
  tables: [
    ProductCategories,
    Products,
    ProductVariants,
    PhysicalUnits,
    StockMovements,
  ],
)
class CatalogDao extends DatabaseAccessor<AppDatabase> with _$CatalogDaoMixin {
  CatalogDao(super.db);

  Future<void> insertCategory(ProductCategoriesCompanion companion) =>
      into(productCategories).insert(companion);

  Future<ProductCategory> getCategoryById(String id) =>
      (select(productCategories)..where((t) => t.id.equals(id))).getSingle();

  Future<void> insertProduct(ProductsCompanion companion) =>
      into(products).insert(companion);

  Future<Product> getProductById(String id) =>
      (select(products)..where((t) => t.id.equals(id))).getSingle();

  Future<void> insertVariant(ProductVariantsCompanion companion) =>
      into(productVariants).insert(companion);

  Future<ProductVariant> getVariantById(String id) =>
      (select(productVariants)..where((t) => t.id.equals(id))).getSingle();

  Future<void> insertUnit(PhysicalUnitsCompanion companion) =>
      into(physicalUnits).insert(companion);

  Future<PhysicalUnit> getUnitById(String id) =>
      (select(physicalUnits)..where((t) => t.id.equals(id))).getSingle();

  Future<PhysicalUnit?> findUnitById({
    required String orgId,
    required String id,
  }) =>
      (select(physicalUnits)
            ..where((t) => t.id.equals(id) & t.orgId.equals(orgId)))
          .getSingleOrNull();

  Future<PhysicalUnit?> findUnitByBarcode({
    required String orgId,
    required String normalizedBarcode,
  }) =>
      (select(physicalUnits)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.archivedAt.isNull() &
                  t.barcode.equals(normalizedBarcode),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<List<PhysicalUnit>> getAvailableUnitsForVariant({
    required String orgId,
    required String variantId,
  }) =>
      (select(physicalUnits)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.variantId.equals(variantId) &
                  t.archivedAt.isNull() &
                  t.status.equals(PhysicalUnitStatus.available.dbValue),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.barcode)]))
          .get();

  Future<void> updateUnitById(String id, PhysicalUnitsCompanion companion) =>
      (update(physicalUnits)..where((t) => t.id.equals(id))).write(companion);

  Future<void> insertStockMovement(StockMovementsCompanion companion) =>
      into(stockMovements).insert(companion);

  Future<List<StockMovement>> getMovementsForUnit(String unitId) =>
      (select(stockMovements)
            ..where((t) => t.physicalUnitId.equals(unitId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();
}

