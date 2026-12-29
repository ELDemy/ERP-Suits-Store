import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/catalog_entities.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

class CreateCategoryUseCase {
  const CreateCategoryUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<ProductCategoryEntity>> call(
    ActingContext actor,
    CreateCategoryParams params,
  ) =>
      _repository.createCategory(actor, params);
}
