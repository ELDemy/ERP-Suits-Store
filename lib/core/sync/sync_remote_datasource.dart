import '../domain/erp_enums.dart';
import 'sync_models.dart';

/// Contract for communicating with Supabase sync RPCs.
abstract interface class SyncRemoteDataSource {
  Future<RegisteredDevice> registerDevice({
    required String deviceId,
    required String name,
    required DevicePlatform platform,
  });

  Future<SyncPushResult> executeOperation({
    required String operationId,
    required String rpcName,
    required Map<String, Object?> payload,
  });

  Future<PullChangesBatch> pullChanges({
    required int lastPulledSeq,
    String? branchId,
  });
}
