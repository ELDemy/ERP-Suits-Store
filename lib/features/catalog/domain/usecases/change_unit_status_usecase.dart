import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

class ChangeUnitStatusUseCase {
  const ChangeUnitStatusUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<void>> call(
    ActingContext actor,
    ChangeUnitStatusParams params,
  ) =>
      _repository.changeUnitStatus(actor, params);
}
