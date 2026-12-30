import '../../../../core/sync/sync_local_store.dart';
import '../../../../core/sync/sync_models.dart';

class GetSyncStatusUseCase {
  const GetSyncStatusUseCase(this._localStore);

  final SyncLocalStore _localStore;

  Future<SyncStatusSnapshot> call(String orgId) =>
      _localStore.getSyncSnapshot(orgId);
}

