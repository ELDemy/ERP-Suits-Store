import '../domain/erp_enums.dart';
import '../errors/app_error.dart';

/// Server-assigned device registration returned by `register_device`.
final class RegisteredDevice {
  const RegisteredDevice({
    required this.id,
    required this.orgId,
    required this.deviceNum,
    required this.name,
    required this.platform,
    required this.isRevoked,
    required this.registeredAt,
  });

  final String id;
  final String orgId;
  final int deviceNum;
  final String name;
  final DevicePlatform platform;
  final bool isRevoked;
  final String registeredAt;
}

/// Full row projection of `local_outbox_ops` used by the live sync engine.
final class OutboxOpRecord {
  const OutboxOpRecord({
    required this.operationId,
    required this.seqOrder,
    required this.rpcName,
    required this.payload,
    required this.writes,
    required this.needs,
    required this.status,
    this.lastError,
  });

  final String operationId;
  final int seqOrder;
  final String rpcName;
  final Map<String, Object?> payload;
  final Set<String> writes;
  final Set<String> needs;
  final OutboxStatus status;
  final String? lastError;
}

/// Outcome returned by an idempotent server write RPC.
final class SyncPushResult {
  const SyncPushResult({required this.applied, required this.syncSeq});

  final bool applied;
  final int syncSeq;
}

/// Delta payload returned by `pull_changes`.
final class PullChangesBatch {
  const PullChangesBatch({
    required this.upToSeq,
    required this.rowsByTable,
  });

  final int upToSeq;
  final Map<String, List<Map<String, Object?>>> rowsByTable;

  int get totalRows =>
      rowsByTable.values.fold<int>(0, (sum, rows) => sum + rows.length);
}

/// Summary of one full push + pull sync cycle.
final class SyncCycleReport {
  const SyncCycleReport({
    required this.pushedCount,
    required this.failedOpCount,
    required this.pulledRowCount,
    required this.newCursorSeq,
    this.stoppedByError,
  });

  final int pushedCount;
  final int failedOpCount;
  final int pulledRowCount;
  final int newCursorSeq;

  /// Populated when a transport/auth error stopped the cycle early so the UI
  /// can show a localized message without losing pending ops.
  final AppError? stoppedByError;
}

/// Read-only snapshot of local sync state & pending queue counts.
final class SyncStatusSnapshot {
  const SyncStatusSnapshot({
    required this.isDeviceRegistered,
    this.deviceId,
    this.deviceNum,
    required this.lastPulledSeq,
    this.lastSyncedAtIso,
    required this.pendingOutboxCount,
    required this.failedOutboxCount,
    required this.pendingAttachmentCount,
  });

  final bool isDeviceRegistered;
  final String? deviceId;
  final int? deviceNum;
  final int lastPulledSeq;
  final String? lastSyncedAtIso;
  final int pendingOutboxCount;
  final int failedOutboxCount;
  final int pendingAttachmentCount;
}
