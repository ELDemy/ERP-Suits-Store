import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/catalog_entities.dart';
import '../daos/catalog_dao.dart';
import '../mappers/catalog_mapper.dart';
import 'catalog_local_datasource.dart';

final class CatalogLocalDataSourceImpl implements CatalogLocalDataSource {
  const CatalogLocalDataSourceImpl(this._dao);

  final CatalogDao _dao;

  @override
  Future<ProductCategoryEntity> insertCategory(
    ProductCategoryEntity category, {
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.insertCategory(
      category.toInsertCompanion(actor: actor, now: now),
    );
    return (await _dao.getCategoryById(category.id)).toEntity();
  }

  @override
  Future<List<ProductCategoryEntity>> listCategories(String orgId) async =>
      (await _dao.listCategories(orgId)).map((row) => row.toEntity()).toList();

  @override
  Future<ProductColorEntity> insertColor(
    ProductColorEntity color, {
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.insertColor(color.toInsertCompanion(actor: actor, now: now));
    return (await _dao.getColorById(color.id)).toEntity();
  }

  @override
  Future<ProductColorEntity?> findColorByNameSearch({
    required String orgId,
    required String nameSearch,
  }) async =>
      (await _dao.findColorByNameSearch(
        orgId: orgId,
        nameSearch: nameSearch,
      ))
          ?.toEntity();

  @override
  Future<List<ProductColorEntity>> listColors(String orgId) async =>
      (await _dao.listColors(orgId)).map((row) => row.toEntity()).toList();

  @override
  Future<ProductEntity> insertProduct(
    ProductEntity product, {
    required ActingContext actor,
    required String now,
    String? pieceChecklistOverrideJson,
  }) async {
    await _dao.insertProduct(
      product.toInsertCompanion(
        actor: actor,
        now: now,
        pieceChecklistOverrideJson: pieceChecklistOverrideJson,
      ),
    );
    return (await _dao.getProductById(product.id)).toEntity();
  }

  @override
  Future<ProductEntity?> findProductById({
    required String orgId,
    required String id,
  }) async =>
      (await _dao.findProductById(orgId: orgId, id: id))?.toEntity();

  @override
  Future<void> updateProduct(
    ProductEntity product, {
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateProductById(
        product.id,
        product.toUpdateCompanion(actor: actor, now: now),
      );

  @override
  Future<void> archiveProduct({
    required String id,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateProductById(
        id,
        ProductsCompanion(
          archivedAt: Value(now),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<ProductVariantEntity> insertVariant(
    ProductVariantEntity variant, {
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.insertVariant(
      variant.toInsertCompanion(actor: actor, now: now),
    );
    return (await _dao.getVariantById(variant.id)).toEntity();
  }

  @override
  Future<ProductVariantEntity?> findVariantById({
    required String orgId,
    required String id,
  }) async =>
      (await _dao.findVariantById(orgId: orgId, id: id))?.toEntity();

  @override
  Future<void> updateVariant(
    ProductVariantEntity variant, {
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateVariantById(
        variant.id,
        variant.toUpdateCompanion(actor: actor, now: now),
      );

  @override
  Future<void> archiveVariant({
    required String id,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateVariantById(
        id,
        ProductVariantsCompanion(
          archivedAt: Value(now),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<List<CatalogVariantCardEntity>> listVariantCards({
    required String orgId,
    required String branchId,
  }) async {
    final categories = await _dao.listCategories(orgId);
    final products = await _dao.listProducts(orgId);
    final variants = await _dao.listActiveVariants(orgId);
    final units = await _dao.listActiveUnitsForBranch(
      orgId: orgId,
      branchId: branchId,
    );
    final photoPaths = await _dao.listLatestVariantPhotoPaths(orgId);

    final categoryById = {for (final c in categories) c.id: c.toEntity()};
    final productById = {for (final p in products) p.id: p.toEntity()};
    final availableCounts = <String, int>{};
    final totalCounts = <String, int>{};

    for (final unit in units) {
      totalCounts[unit.variantId] = (totalCounts[unit.variantId] ?? 0) + 1;
      if (unit.status == PhysicalUnitStatus.available.dbValue) {
        availableCounts[unit.variantId] =
            (availableCounts[unit.variantId] ?? 0) + 1;
      }
    }

    final cards = <CatalogVariantCardEntity>[];
    for (final variant in variants) {
      final product = productById[variant.productId];
      if (product == null) continue;
      final category = categoryById[product.categoryId];
      if (category == null) continue;
      cards.add(
        CatalogVariantCardEntity(
          variant: variant.toEntity(),
          product: product,
          category: category,
          availableCount: availableCounts[variant.id] ?? 0,
          totalUnitCount: totalCounts[variant.id] ?? 0,
          photoLocalPath: photoPaths[variant.id],
        ),
      );
    }
    return cards;
  }

  @override
  Future<CatalogVariantDetailsEntity?> getVariantDetails({
    required String orgId,
    required String branchId,
    required String variantId,
  }) async {
    final variantRow = await _dao.findVariantById(orgId: orgId, id: variantId);
    if (variantRow == null || variantRow.archivedAt != null) return null;

    final productRow = await _dao.findProductById(
      orgId: orgId,
      id: variantRow.productId,
    );
    if (productRow == null || productRow.archivedAt != null) return null;

    final categoryRow = await _dao.findCategoryById(
      orgId: orgId,
      id: productRow.categoryId,
    );
    if (categoryRow == null || categoryRow.archivedAt != null) return null;

    final unitRows = await _dao.listUnitsForVariant(
      orgId: orgId,
      variantId: variantId,
      branchId: branchId,
    );
    final photoPaths = await _dao.listLatestVariantPhotoPaths(orgId);
    final units = unitRows.map((r) => r.toEntity()).toList();
    final rentedUnitIds = await _dao.listCurrentlyRentedUnitIds(
      orgId: orgId,
      branchId: branchId,
    );
    final availableCount = units
        .where(
          (u) =>
              u.status == PhysicalUnitStatus.available &&
              !rentedUnitIds.contains(u.id),
        )
        .length;

    return CatalogVariantDetailsEntity(
      card: CatalogVariantCardEntity(
        variant: variantRow.toEntity(),
        product: productRow.toEntity(),
        category: categoryRow.toEntity(),
        availableCount: availableCount,
        totalUnitCount: units.length,
        photoLocalPath: photoPaths[variantId],
      ),
      units: units,
      rentedUnitIds: rentedUnitIds,
    );
  }

  @override
  Future<List<BranchUnitCountEntity>> getOtherBranchUnitCounts({
    required String orgId,
    required String excludeBranchId,
    required String variantId,
  }) async {
    final rows = await _dao.getLocalOtherBranchUnitCounts(
      orgId: orgId,
      excludeBranchId: excludeBranchId,
      variantId: variantId,
    );
    return rows
        .map(
          (r) => BranchUnitCountEntity(
            branchId: r.read<String>('branch_id'),
            branchName: r.read<String>('branch_name'),
            availableCount: r.read<int>('available_count'),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<PhysicalUnitEntity> insertUnitWithMovement({
    required PhysicalUnitEntity unit,
    required String movementId,
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.insertUnit(unit.toInsertCompanion(actor: actor, now: now));
    await _dao.insertStockMovement(
      StockMovementsCompanion.insert(
        id: movementId,
        orgId: actor.orgId,
        branchId: actor.branchId,
        physicalUnitId: unit.id,
        reason: StockMovementReason.purchaseReceipt.dbValue,
        note: Value(unit.conditionNote),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      ),
    );
    return (await _dao.getUnitById(unit.id)).toEntity();
  }

  @override
  Future<PhysicalUnitEntity?> findUnitById({
    required String orgId,
    required String id,
  }) async =>
      (await _dao.findUnitById(orgId: orgId, id: id))?.toEntity();

  @override
  Future<PhysicalUnitEntity?> findUnitByBarcode({
    required String orgId,
    required String normalizedBarcode,
  }) async =>
      (await _dao.findUnitByBarcode(
        orgId: orgId,
        normalizedBarcode: normalizedBarcode,
      ))
          ?.toEntity();

  @override
  Future<List<PhysicalUnitEntity>> getAvailableUnitsForVariant({
    required String orgId,
    required String variantId,
  }) async =>
      (await _dao.getAvailableUnitsForVariant(
        orgId: orgId,
        variantId: variantId,
      ))
          .map((row) => row.toEntity())
          .toList();

  @override
  Future<List<StockMovementEntity>> getMovementsForUnit({
    required String orgId,
    required String unitId,
  }) async =>
      (await _dao.getMovementsForUnit(unitId))
          .where((row) => row.orgId == orgId)
          .map((row) => row.toEntity())
          .toList();

  @override
  Future<void> updateUnitStatusWithMovement({
    required String physicalUnitId,
    required PhysicalUnitStatus newStatus,
    required StockMovementReason reason,
    required String movementId,
    required ActingContext actor,
    required String now,
    String? orderLineId,
    String? note,
    String? fallbackConditionNote,
  }) async {
    await _dao.updateUnitById(
      physicalUnitId,
      PhysicalUnitsCompanion(
        status: Value(newStatus.dbValue),
        conditionNote: Value(note ?? fallbackConditionNote),
        editedAt: Value(now),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      ),
    );
    await _dao.insertStockMovement(
      StockMovementsCompanion.insert(
        id: movementId,
        orgId: actor.orgId,
        branchId: actor.branchId,
        physicalUnitId: physicalUnitId,
        reason: reason.dbValue,
        orderLineId: Value(orderLineId),
        note: Value(note),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      ),
    );
  }
}
