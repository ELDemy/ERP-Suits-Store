import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/catalog_tables.dart';
import '../../../../core/domain/erp_enums.dart';

part 'catalog_dao.g.dart';

@DriftAccessor(
  tables: [
    ProductCategories,
    ProductColors,
    Products,
    ProductVariants,
    PhysicalUnits,
    StockMovements,
  ],
)
class CatalogDao extends DatabaseAccessor<AppDatabase> with _$CatalogDaoMixin {
  CatalogDao(super.db);

  // Categories
  Future<void> insertCategory(ProductCategoriesCompanion companion) =>
      into(productCategories).insert(companion);

  Future<ProductCategory> getCategoryById(String id) =>
      (select(productCategories)..where((t) => t.id.equals(id))).getSingle();

  Future<ProductCategory?> findCategoryById({
    required String orgId,
    required String id,
  }) =>
      (select(productCategories)
            ..where((t) => t.orgId.equals(orgId) & t.id.equals(id)))
          .getSingleOrNull();

  Future<List<ProductCategory>> listCategories(String orgId) =>
      (select(productCategories)
            ..where((t) => t.orgId.equals(orgId) & t.archivedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.nameAr)]))
          .get();

  // Colors
  Future<void> insertColor(ProductColorsCompanion companion) =>
      into(productColors).insert(companion);

  Future<ProductColor> getColorById(String id) =>
      (select(productColors)..where((t) => t.id.equals(id))).getSingle();

  Future<ProductColor?> findColorByNameSearch({
    required String orgId,
    required String nameSearch,
  }) =>
      (select(productColors)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.archivedAt.isNull() &
                  t.nameSearch.equals(nameSearch),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<List<ProductColor>> listColors(String orgId) => (select(productColors)
        ..where((t) => t.orgId.equals(orgId) & t.archivedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .get();

  // Products
  Future<void> insertProduct(ProductsCompanion companion) =>
      into(products).insert(companion);

  Future<Product> getProductById(String id) =>
      (select(products)..where((t) => t.id.equals(id))).getSingle();

  Future<Product?> findProductById({
    required String orgId,
    required String id,
  }) =>
      (select(products)
            ..where((t) => t.orgId.equals(orgId) & t.id.equals(id)))
          .getSingleOrNull();

  Future<void> updateProductById(String id, ProductsCompanion companion) =>
      (update(products)..where((t) => t.id.equals(id))).write(companion);

  Future<List<Product>> listProducts(String orgId) => (select(products)
        ..where((t) => t.orgId.equals(orgId) & t.archivedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .get();

  // Variants
  Future<void> insertVariant(ProductVariantsCompanion companion) =>
      into(productVariants).insert(companion);

  Future<ProductVariant> getVariantById(String id) =>
      (select(productVariants)..where((t) => t.id.equals(id))).getSingle();

  Future<ProductVariant?> findVariantById({
    required String orgId,
    required String id,
  }) =>
      (select(productVariants)
            ..where((t) => t.orgId.equals(orgId) & t.id.equals(id)))
          .getSingleOrNull();

  Future<void> updateVariantById(
    String id,
    ProductVariantsCompanion companion,
  ) =>
      (update(productVariants)..where((t) => t.id.equals(id))).write(companion);

  Future<List<ProductVariant>> listActiveVariants(String orgId) =>
      (select(productVariants)
            ..where((t) => t.orgId.equals(orgId) & t.archivedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.color),
              (t) => OrderingTerm.asc(t.size),
            ]))
          .get();

  // Physical Units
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

  Future<List<PhysicalUnit>> listUnitsForVariant({
    required String orgId,
    required String variantId,
    String? branchId,
  }) =>
      (select(physicalUnits)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.variantId.equals(variantId) &
                  t.archivedAt.isNull() &
                  (branchId == null
                      ? const Constant(true)
                      : t.branchId.equals(branchId)),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.barcode)]))
          .get();

  Future<List<PhysicalUnit>> listActiveUnitsForBranch({
    required String orgId,
    required String branchId,
  }) =>
      (select(physicalUnits)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.branchId.equals(branchId) &
                  t.archivedAt.isNull(),
            ))
          .get();

  Future<void> updateUnitById(String id, PhysicalUnitsCompanion companion) =>
      (update(physicalUnits)..where((t) => t.id.equals(id))).write(companion);

  // Stock Movements
  Future<void> insertStockMovement(StockMovementsCompanion companion) =>
      into(stockMovements).insert(companion);

  Future<List<StockMovement>> getMovementsForUnit(String unitId) =>
      (select(stockMovements)
            ..where((t) => t.physicalUnitId.equals(unitId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  /// Unit IDs in [branchId] currently handed out on an active rental line.
  Future<Set<String>> listCurrentlyRentedUnitIds({
    required String orgId,
    required String branchId,
  }) async {
    final rows = await customSelect(
      '''
      SELECT DISTINCT ol.physical_unit_id AS unit_id
      FROM order_lines ol
      WHERE ol.org_id = ?
        AND ol.branch_id = ?
        AND ol.physical_unit_id IS NOT NULL
        AND ol.stage = ?
        AND ol.archived_at IS NULL
      ''',
      variables: [
        Variable.withString(orgId),
        Variable.withString(branchId),
        Variable.withString(OrderLineStage.handedOver.dbValue),
      ],
    ).get();
    return rows.map((r) => r.read<String>('unit_id')).toSet();
  }

  /// Latest local file path per `product_variant` ID (`product_photo`).
  Future<Map<String, String>> listLatestVariantPhotoPaths(String orgId) async {
    final rows = await customSelect(
      '''
      SELECT a.owner_id AS variant_id, f.local_path AS local_path, a.created_at
      FROM attachments a
      JOIN local_attachment_files f ON f.attachment_id = a.id
      WHERE a.org_id = ?
        AND a.owner_type = 'product_variant'
        AND a.purpose = 'product_photo'
        AND a.archived_at IS NULL
      ORDER BY a.created_at DESC
      ''',
      variables: [Variable.withString(orgId)],
    ).get();
    final map = <String, String>{};
    for (final row in rows) {
      final variantId = row.read<String>('variant_id');
      map.putIfAbsent(variantId, () => row.read<String>('local_path'));
    }
    return map;
  }

  /// Local Drift fallback for other-branch available counts (complete for
  /// staff with `can_view_all_branches`).
  Future<List<QueryRow>> getLocalOtherBranchUnitCounts({
    required String orgId,
    required String excludeBranchId,
    required String variantId,
  }) =>
      customSelect(
        '''
        SELECT
          b.id AS branch_id,
          b.name AS branch_name,
          COUNT(u.id) AS available_count
        FROM branches b
        LEFT JOIN physical_units u
          ON u.org_id = b.org_id
         AND u.branch_id = b.id
         AND u.variant_id = ?
         AND u.status = ?
         AND u.archived_at IS NULL
         AND NOT EXISTS (
           SELECT 1
           FROM order_lines ol
           WHERE ol.org_id = b.org_id
             AND ol.physical_unit_id = u.id
             AND ol.stage = ?
             AND ol.archived_at IS NULL
         )
        WHERE b.org_id = ?
          AND b.id <> ?
          AND b.is_active = 1
          AND b.archived_at IS NULL
        GROUP BY b.id, b.name, b.branch_num
        ORDER BY b.branch_num ASC, b.name ASC
        ''',
        variables: [
          Variable.withString(variantId),
          Variable.withString(PhysicalUnitStatus.available.dbValue),
          Variable.withString(OrderLineStage.handedOver.dbValue),
          Variable.withString(orgId),
          Variable.withString(excludeBranchId),
        ],
      ).get();
}
