import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/catalog_entities.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

class CreateProductUseCase {
  const CreateProductUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<ProductEntity>> call(
    ActingContext actor,
    CreateProductParams params,
  ) =>
      _repository.createProduct(actor, params);
}
