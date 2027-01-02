import '../../../../core/errors/result.dart';
import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

class ListCategoriesUseCase {
  const ListCategoriesUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<List<ProductCategoryEntity>>> call(String orgId) =>
      _repository.listCategories(orgId);
}

