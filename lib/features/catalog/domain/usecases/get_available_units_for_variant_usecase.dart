import '../../../../core/errors/result.dart';
import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

class GetAvailableUnitsForVariantUseCase {
  const GetAvailableUnitsForVariantUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<List<PhysicalUnitEntity>>> call(
    String orgId,
    String variantId,
  ) =>
      _repository.getAvailableUnitsForVariant(orgId, variantId);
}

