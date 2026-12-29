import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/catalog_entities.dart';

abstract interface class CatalogLocalDataSource {
  Future<ProductCategoryEntity> insertCategory(
    ProductCategoryEntity category, {
    required ActingContext actor,
    required String now,
  });
  Future<ProductEntity> insertProduct(
    ProductEntity product, {
    required ActingContext actor,
    required String now,
    String? pieceChecklistOverrideJson,
  });
  Future<ProductVariantEntity> insertVariant(
    ProductVariantEntity variant, {
    required ActingContext actor,
    required String now,
  });
  Future<PhysicalUnitEntity> insertUnitWithMovement({
    required PhysicalUnitEntity unit,
    required String movementId,
    required ActingContext actor,
    required String now,
  });
  Future<PhysicalUnitEntity?> findUnitById({
    required String orgId,
    required String id,
  });
  Future<PhysicalUnitEntity?> findUnitByBarcode({
    required String orgId,
    required String normalizedBarcode,
  });
  Future<List<PhysicalUnitEntity>> getAvailableUnitsForVariant({
    required String orgId,
    required String variantId,
  });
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
  });
}
