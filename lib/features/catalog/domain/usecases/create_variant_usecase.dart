import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/catalog_entities.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

class CreateVariantUseCase {
  const CreateVariantUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<ProductVariantEntity>> call(
    ActingContext actor,
    CreateVariantParams params,
  ) =>
      _repository.createVariant(actor, params);
}
