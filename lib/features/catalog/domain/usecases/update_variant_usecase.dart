import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

class UpdateVariantUseCase {
  const UpdateVariantUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<void>> call(
    ActingContext actor,
    UpdateVariantParams params,
  ) =>
      _repository.updateVariant(actor, params);
}

