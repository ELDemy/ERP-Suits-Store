import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../repositories/catalog_repository.dart';

class ArchiveVariantUseCase {
  const ArchiveVariantUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<void>> call({
    required ActingContext actor,
    required String variantId,
  }) =>
      _repository.archiveVariant(actor: actor, variantId: variantId);
}

