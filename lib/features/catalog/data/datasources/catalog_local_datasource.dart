import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/catalog_entities.dart';

abstract interface class CatalogLocalDataSource {
  Future<ProductCategoryEntity> insertCategory(
    ProductCategoryEntity category, {
    required ActingContext actor,
    required String now,
  });
  Future<List<ProductCategoryEntity>> listCategories(String orgId);

  Future<ProductColorEntity> insertColor(
    ProductColorEntity color, {
    required ActingContext actor,
    required String now,
  });
  Future<ProductColorEntity?> findColorByNameSearch({
    required String orgId,
    required String nameSearch,
  });
  Future<List<ProductColorEntity>> listColors(String orgId);

  Future<ProductEntity> insertProduct(
    ProductEntity product, {
    required ActingContext actor,
    required String now,
    String? pieceChecklistOverrideJson,
  });
  Future<ProductEntity?> findProductById({
    required String orgId,
    required String id,
  });
  Future<void> updateProduct(
    ProductEntity product, {
    required ActingContext actor,
    required String now,
  });
  Future<void> archiveProduct({
    required String id,
    required ActingContext actor,
    required String now,
  });

  Future<ProductVariantEntity> insertVariant(
    ProductVariantEntity variant, {
    required ActingContext actor,
    required String now,
  });
  Future<ProductVariantEntity?> findVariantById({
    required String orgId,
    required String id,
  });
  Future<void> updateVariant(
    ProductVariantEntity variant, {
    required ActingContext actor,
    required String now,
  });
  Future<void> archiveVariant({
    required String id,
    required ActingContext actor,
    required String now,
  });

  Future<List<CatalogVariantCardEntity>> listVariantCards({
    required String orgId,
    required String branchId,
  });
  Future<CatalogVariantDetailsEntity?> getVariantDetails({
    required String orgId,
    required String branchId,
    required String variantId,
  });

  Future<List<BranchUnitCountEntity>> getOtherBranchUnitCounts({
    required String orgId,
    required String excludeBranchId,
    required String variantId,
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
  Future<List<StockMovementEntity>> getMovementsForUnit({
    required String orgId,
    required String unitId,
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
