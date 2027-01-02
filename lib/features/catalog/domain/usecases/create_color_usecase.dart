import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/catalog_entities.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

class CreateColorUseCase {
  const CreateColorUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<ProductColorEntity>> call(
    ActingContext actor,
    CreateColorParams params,
  ) =>
      _repository.createColor(actor, params);
}

