import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/catalog_entities.dart';
import '../params/catalog_params.dart';

abstract interface class CatalogRepository {
  Future<Result<ProductCategoryEntity>> createCategory(
    ActingContext actor,
    CreateCategoryParams params,
  );

  Future<Result<ProductEntity>> createProduct(
    ActingContext actor,
    CreateProductParams params,
  );

  Future<Result<ProductVariantEntity>> createVariant(
    ActingContext actor,
    CreateVariantParams params,
  );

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
}
