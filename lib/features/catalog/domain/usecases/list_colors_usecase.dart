import '../../../../core/errors/result.dart';
import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

class ListColorsUseCase {
  const ListColorsUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<List<ProductColorEntity>>> call(String orgId) =>
      _repository.listColors(orgId);
}

