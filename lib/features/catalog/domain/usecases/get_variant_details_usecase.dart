import '../../../../core/errors/result.dart';
import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

class GetVariantDetailsUseCase {
  const GetVariantDetailsUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<CatalogVariantDetailsEntity?>> call({
    required String orgId,
    required String branchId,
    required String variantId,
  }) =>
      _repository.getVariantDetails(
        orgId: orgId,
        branchId: branchId,
        variantId: variantId,
      );
}

