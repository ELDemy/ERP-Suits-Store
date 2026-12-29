import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/catalog_entities.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

class CreatePhysicalUnitUseCase {
  const CreatePhysicalUnitUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<PhysicalUnitEntity>> call(
    ActingContext actor,
    CreatePhysicalUnitParams params,
  ) =>
      _repository.createPhysicalUnit(actor, params);
}
