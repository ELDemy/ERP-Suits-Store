import '../domain/erp_enums.dart';
import 'sync_models.dart';

/// Local Drift persistence contract used by [SyncEngine].
abstract interface class SyncLocalStore {
  Future<int> getLastPulledSeq(String orgId);

  Future<SyncStatusSnapshot> getSyncSnapshot(String orgId);

  Future<void> saveRegisteredDevice(RegisteredDevice device);

  Future<List<OutboxOpRecord>> loadOutboxOps();

  Future<void> updateOutboxStatus({
    required String operationId,
    required OutboxStatus status,
    String? lastError,
  });

  /// Applies pulled rows in FK parent-before-child order and advances
  /// `local_sync_state.last_pulled_seq = batch.upToSeq` only at the end of the
  /// same transaction.
  Future<void> applyPulledBatch({
    required String orgId,
    required PullChangesBatch batch,
    required String syncedAtIso,
  });
}
