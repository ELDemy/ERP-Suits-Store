import '../../domain/entities/catalog_entities.dart';

abstract interface class CatalogRemoteDataSource {
  Future<List<BranchUnitCountEntity>> getOtherBranchUnitCounts(
    String variantId,
  );
}

