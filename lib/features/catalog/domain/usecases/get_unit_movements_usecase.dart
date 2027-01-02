import '../../../../core/errors/result.dart';
import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

class GetUnitMovementsUseCase {
  const GetUnitMovementsUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<List<StockMovementEntity>>> call({
    required String orgId,
    required String unitId,
  }) =>
      _repository.getMovementsForUnit(orgId: orgId, unitId: unitId);
}

