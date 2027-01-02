import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/sync/sync_constants.dart';
import '../../domain/entities/catalog_entities.dart';
import 'catalog_remote_datasource.dart';

final class SupabaseCatalogRemoteDataSourceImpl
    implements CatalogRemoteDataSource {
  const SupabaseCatalogRemoteDataSourceImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<List<BranchUnitCountEntity>> getOtherBranchUnitCounts(
    String variantId,
  ) async {
    final raw = await _client.rpc(
      SyncRpcNames.getOtherBranchUnitCounts,
      params: {SyncRpcParams.variantId: variantId},
    );
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (row) => BranchUnitCountEntity(
            branchId: row['branch_id']?.toString() ?? '',
            branchName: row['branch_name']?.toString() ?? '',
            availableCount: (row['available_count'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList(growable: false);
  }
}

