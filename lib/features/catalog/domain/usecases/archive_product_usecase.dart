import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../repositories/catalog_repository.dart';

class ArchiveProductUseCase {
  const ArchiveProductUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<void>> call({
    required ActingContext actor,
    required String productId,
  }) =>
      _repository.archiveProduct(actor: actor, productId: productId);
}

