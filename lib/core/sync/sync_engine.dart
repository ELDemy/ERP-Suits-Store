import '../domain/erp_enums.dart';
import '../errors/errors.dart';
import 'outbox_eligibility.dart';
import 'sync_local_store.dart';
import 'sync_models.dart';
import 'sync_remote_datasource.dart';

/// Orchestrates device provisioning, dependency-scoped outbox pushes, and
/// commit-ordered delta pulls against Supabase.
class SyncEngine {
  SyncEngine({
    required SyncRemoteDataSource remote,
    required SyncLocalStore local,
    DateTime Function()? clock,
  })  : _remote = remote,
        _local = local,
        _clock = clock ?? DateTime.now;

  final SyncRemoteDataSource _remote;
  final SyncLocalStore _local;
  final DateTime Function() _clock;

  /// Provisions (or fetches) this installation's org-wide `device_num` and
  /// rejects revoked devices before persisting them as active.
  Future<Result<RegisteredDevice>> registerDevice({
    required String deviceId,
    required String name,
    required DevicePlatform platform,
  }) =>
      safeCall(() async {
        final device = await _remote.registerDevice(
          deviceId: deviceId,
          name: name,
          platform: platform,
        );
        if (device.isRevoked) {
          throw DeviceRevokedError(deviceId: device.id);
        }
        await _local.saveRegisteredDevice(device);
        return device;
      });

  /// Runs one push-then-pull sync cycle for [orgId].
  ///
  /// - Transport/auth failures pause the push loop immediately (leaving ops
  ///   `pending` for retry) and skip pull.
  /// - Deterministic server failures mark only the failing op `failed` and
  ///   hold back only operations that transitively depend on its `writes`.
  /// - `last_pulled_seq` advances only after all pulled rows apply cleanly.
  Future<Result<SyncCycleReport>> syncNow({
    required String orgId,
    String? branchId,
  }) =>
      safeCall(() async {
        final allOps = await _local.loadOutboxOps();
        final summaries = allOps
            .map(
              (op) => OutboxOperationSummary(
                operationId: op.operationId,
                seqOrder: op.seqOrder,
                status: op.status,
                writes: op.writes,
                needs: op.needs,
              ),
            )
            .toList(growable: false);
        final eligibleIds =
            selectEligibleOutboxOps(summaries).map((s) => s.operationId).toSet();
        final eligibleOps = allOps
            .where((op) => eligibleIds.contains(op.operationId))
            .toList(growable: false);

        final blockedInPass = <String>{};
        var pushedCount = 0;
        var failedOpCount = 0;

        for (final op in eligibleOps) {
          if (op.needs.any(blockedInPass.contains) ||
              op.writes.any(blockedInPass.contains)) {
            blockedInPass.addAll(op.writes);
            continue;
          }
          await _local.updateOutboxStatus(
            operationId: op.operationId,
            status: OutboxStatus.syncing,
          );
          try {
            await _remote.executeOperation(
              operationId: op.operationId,
              rpcName: op.rpcName,
              payload: op.payload,
            );
            await _local.updateOutboxStatus(
              operationId: op.operationId,
              status: OutboxStatus.done,
            );
            pushedCount++;
          } catch (error) {
            final appError = mapExceptionToAppError(error);
            if (_isTransientOrAuthError(appError)) {
              await _local.updateOutboxStatus(
                operationId: op.operationId,
                status: OutboxStatus.pending,
                lastError: _formatErrorCode(appError),
              );
              final cursor = await _local.getLastPulledSeq(orgId);
              return SyncCycleReport(
                pushedCount: pushedCount,
                failedOpCount: failedOpCount,
                pulledRowCount: 0,
                newCursorSeq: cursor,
                stoppedByError: appError,
              );
            }
            blockedInPass.addAll(op.writes);
            await _local.updateOutboxStatus(
              operationId: op.operationId,
              status: OutboxStatus.failed,
              lastError: _formatErrorCode(appError),
            );
            failedOpCount++;
          }
        }

        final currentCursor = await _local.getLastPulledSeq(orgId);
        final batch = await _remote.pullChanges(
          lastPulledSeq: currentCursor,
          branchId: branchId,
        );
        await _local.applyPulledBatch(
          orgId: orgId,
          batch: batch,
          syncedAtIso: _clock().toUtc().toIso8601String(),
        );
        return SyncCycleReport(
          pushedCount: pushedCount,
          failedOpCount: failedOpCount,
          pulledRowCount: batch.totalRows,
          newCursorSeq: batch.upToSeq,
        );
      });

  bool _isTransientOrAuthError(AppError error) => switch (error) {
        NoInternetError() => true,
        RequestTimeoutError() => true,
        DeviceRevokedError() => true,
        HttpStatusError(:final statusCode) =>
          statusCode == 401 || statusCode == 408 || statusCode >= 500,
        _ => false,
      };

  String _formatErrorCode(AppError error) => switch (error) {
        HttpStatusError(:final statusCode, :final serverMessage) =>
          serverMessage == null || serverMessage.isEmpty
              ? 'http_$statusCode'
              : 'http_$statusCode:$serverMessage',
        NoInternetError() => 'no_internet',
        RequestTimeoutError() => 'timeout',
        DeviceRevokedError() => 'device_revoked',
        SerializationError() => 'serialization_error',
        _ => error.runtimeType.toString(),
      };
}
