import '../../../../core/errors/result.dart';
import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

class ListVariantCardsUseCase {
  const ListVariantCardsUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<List<CatalogVariantCardEntity>>> call({
    required String orgId,
    required String branchId,
  }) =>
      _repository.listVariantCards(orgId: orgId, branchId: branchId);
}

