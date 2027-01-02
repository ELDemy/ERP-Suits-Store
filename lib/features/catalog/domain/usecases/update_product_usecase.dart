import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

class UpdateProductUseCase {
  const UpdateProductUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<void>> call(
    ActingContext actor,
    UpdateProductParams params,
  ) =>
      _repository.updateProduct(actor, params);
}

