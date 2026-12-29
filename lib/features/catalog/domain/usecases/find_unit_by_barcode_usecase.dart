import '../../../../core/errors/result.dart';
import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

class FindUnitByBarcodeUseCase {
  const FindUnitByBarcodeUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<PhysicalUnitEntity?>> call(String orgId, String rawBarcode) =>
      _repository.findUnitByBarcode(orgId, rawBarcode);
}

