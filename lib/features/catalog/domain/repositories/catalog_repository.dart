import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/catalog_entities.dart';
import '../params/catalog_params.dart';

abstract interface class CatalogRepository {
  Future<Result<ProductCategoryEntity>> createCategory(
    ActingContext actor,
    CreateCategoryParams params,
  );
  Future<Result<List<ProductCategoryEntity>>> listCategories(String orgId);

  Future<Result<ProductColorEntity>> createColor(
    ActingContext actor,
    CreateColorParams params,
  );
  Future<Result<List<ProductColorEntity>>> listColors(String orgId);

  Future<Result<ProductEntity>> createProduct(
    ActingContext actor,
    CreateProductParams params,
  );
  Future<Result<void>> updateProduct(
    ActingContext actor,
    UpdateProductParams params,
  );
  Future<Result<void>> archiveProduct({
    required ActingContext actor,
    required String productId,
  });

  Future<Result<ProductVariantEntity>> createVariant(
    ActingContext actor,
    CreateVariantParams params,
  );
  Future<Result<void>> updateVariant(
    ActingContext actor,
    UpdateVariantParams params,
  );
  Future<Result<void>> archiveVariant({
    required ActingContext actor,
    required String variantId,
  });

  Future<Result<List<CatalogVariantCardEntity>>> listVariantCards({
    required String orgId,
    required String branchId,
  });
  Future<Result<CatalogVariantDetailsEntity?>> getVariantDetails({
    required String orgId,
    required String branchId,
    required String variantId,
  });

  Future<Result<List<BranchUnitCountEntity>>> getOtherBranchUnitCounts({
    required String orgId,
    required String branchId,
    required String variantId,
  });

  Future<Result<PhysicalUnitEntity>> createPhysicalUnit(
    ActingContext actor,
    CreatePhysicalUnitParams params,
  );

  Future<Result<void>> changeUnitStatus(
    ActingContext actor,
    ChangeUnitStatusParams params,
  );

  Future<Result<PhysicalUnitEntity?>> findUnitByBarcode(
    String orgId,
    String rawBarcode,
  );

  Future<Result<List<PhysicalUnitEntity>>> getAvailableUnitsForVariant(
    String orgId,
    String variantId,
  );

  Future<Result<List<StockMovementEntity>>> getMovementsForUnit({
    required String orgId,
    required String unitId,
  });
}
