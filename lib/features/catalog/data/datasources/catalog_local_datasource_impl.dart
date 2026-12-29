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

