import '../../../../core/errors/result.dart';
import '../entities/catalog_entities.dart';
import '../repositories/catalog_repository.dart';

class GetOtherBranchUnitCountsUseCase {
  const GetOtherBranchUnitCountsUseCase(this._repository);
  final CatalogRepository _repository;

  Future<Result<List<BranchUnitCountEntity>>> call({
    required String orgId,
    required String branchId,
    required String variantId,
  }) =>
      _repository.getOtherBranchUnitCounts(
        orgId: orgId,
        branchId: branchId,
        variantId: variantId,
      );
}

