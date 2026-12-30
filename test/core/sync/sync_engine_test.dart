import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/errors/errors.dart';
import 'package:suits_store/core/sync/sync_constants.dart';
import 'package:suits_store/core/sync/sync_engine.dart';
import 'package:suits_store/core/sync/sync_local_store.dart';
import 'package:suits_store/core/sync/sync_models.dart';
import 'package:suits_store/core/sync/sync_remote_datasource.dart';

class _FakeRemote implements SyncRemoteDataSource {
  RegisteredDevice? deviceToReturn;
  final Map<String, Object> errorsByOpId = {};
  final List<String> executedOpIds = [];
  PullChangesBatch batchToReturn =
      const PullChangesBatch(upToSeq: 0, rowsByTable: {});

  @override
  Future<RegisteredDevice> registerDevice({
    required String deviceId,
    required String name,
    required DevicePlatform platform,
  }) async =>
      deviceToReturn!;

  @override
  Future<SyncPushResult> executeOperation({
    required String operationId,
    required String rpcName,
    required Map<String, Object?> payload,
  }) async {
    executedOpIds.add(operationId);
    final error = errorsByOpId[operationId];
    if (error != null) throw error;
    return SyncPushResult(applied: true, syncSeq: executedOpIds.length);
  }

  @override
  Future<PullChangesBatch> pullChanges({
    required int lastPulledSeq,
    String? branchId,
  }) async =>
      batchToReturn;
}

class _FakeLocal implements SyncLocalStore {
  int cursor = 0;
  final List<RegisteredDevice> savedDevices = [];
  final List<OutboxOpRecord> ops = [];
  final Map<String, OutboxStatus> statuses = {};
  final List<String> events = [];
  bool throwOnApply = false;

  @override
  Future<int> getLastPulledSeq(String orgId) async => cursor;

  @override
  Future<SyncStatusSnapshot> getSyncSnapshot(String orgId) async =>
      SyncStatusSnapshot(
        isDeviceRegistered: savedDevices.isNotEmpty,
        deviceId: savedDevices.isEmpty ? null : savedDevices.last.id,
        deviceNum: savedDevices.isEmpty ? null : savedDevices.last.deviceNum,
        lastPulledSeq: cursor,
        pendingOutboxCount: ops
            .where((o) => statuses[o.operationId] != OutboxStatus.done)
            .length,
        failedOutboxCount: ops
            .where((o) => statuses[o.operationId] == OutboxStatus.failed)
            .length,
        pendingAttachmentCount: 0,
      );

  @override
  Future<void> saveRegisteredDevice(RegisteredDevice device) async {
    savedDevices.add(device);
  }

  @override
  Future<List<OutboxOpRecord>> loadOutboxOps() async => ops
      .map(
        (op) => OutboxOpRecord(
          operationId: op.operationId,
          seqOrder: op.seqOrder,
          rpcName: op.rpcName,
          payload: op.payload,
          writes: op.writes,
          needs: op.needs,
          status: statuses[op.operationId] ?? op.status,
          lastError: op.lastError,
        ),
      )
      .toList();

  @override
  Future<void> updateOutboxStatus({
    required String operationId,
    required OutboxStatus status,
    String? lastError,
  }) async {
    statuses[operationId] = status;
  }

  @override
  Future<void> applyPulledBatch({
    required String orgId,
    required PullChangesBatch batch,
    required String syncedAtIso,
  }) async {
    events.add('apply_rows');
    if (throwOnApply) throw StateError('disk failure');
    cursor = batch.upToSeq;
    events.add('commit_cursor:$cursor');
  }
}

void main() {
  late _FakeRemote remote;
  late _FakeLocal local;
  late SyncEngine engine;

  setUp(() {
    remote = _FakeRemote();
    local = _FakeLocal();
    engine = SyncEngine(
      remote: remote,
      local: local,
      clock: () => DateTime.utc(2026, 12, 29, 18, 0),
    );
  });

  test('registerDevice persists active device', () async {
    remote.deviceToReturn = const RegisteredDevice(
      id: 'dev-1',
      orgId: 'org-1',
      deviceNum: 1,
      name: 'Cashier PC',
      platform: DevicePlatform.windows,
      isRevoked: false,
      registeredAt: '2026-12-29T18:00:00Z',
    );

    final result = await engine.registerDevice(
      deviceId: 'dev-1',
      name: 'Cashier PC',
      platform: DevicePlatform.windows,
    );

    expect(result.isSuccess, isTrue);
    expect(local.savedDevices, hasLength(1));
  });

  test('registerDevice rejects revoked device without persisting', () async {
    remote.deviceToReturn = const RegisteredDevice(
      id: 'dev-2',
      orgId: 'org-1',
      deviceNum: 2,
      name: 'Lost Tablet',
      platform: DevicePlatform.android,
      isRevoked: true,
      registeredAt: '2026-12-29T18:00:00Z',
    );

    final result = await engine.registerDevice(
      deviceId: 'dev-2',
      name: 'Lost Tablet',
      platform: DevicePlatform.android,
    );

    expect(result.errorOrNull, isA<DeviceRevokedError>());
    expect(local.savedDevices, isEmpty);
  });

  test('server failure holds only dependents while pushing independent op',
      () async {
    local.ops.addAll([
      const OutboxOpRecord(
        operationId: 'op-1',
        seqOrder: 1,
        rpcName: SyncRpcNames.upsertCustomer,
        payload: {},
        writes: {'customer:c1'},
        needs: {},
        status: OutboxStatus.pending,
      ),
      const OutboxOpRecord(
        operationId: 'op-2',
        seqOrder: 2,
        rpcName: SyncRpcNames.createOrder,
        payload: {},
        writes: {'order:o1'},
        needs: {'customer:c1'},
        status: OutboxStatus.pending,
      ),
      const OutboxOpRecord(
        operationId: 'op-3',
        seqOrder: 3,
        rpcName: SyncRpcNames.upsertCustomer,
        payload: {},
        writes: {'customer:c2'},
        needs: {},
        status: OutboxStatus.pending,
      ),
    ]);
    remote.errorsByOpId['op-1'] =
        const HttpStatusError(statusCode: 422, serverMessage: 'invalid_phone');
    remote.batchToReturn = const PullChangesBatch(
      upToSeq: 15,
      rowsByTable: {},
    );

    final result = await engine.syncNow(orgId: 'org-1');
    final report = result.dataOrNull!;

    expect(remote.executedOpIds, ['op-1', 'op-3']);
    expect(local.statuses['op-1'], OutboxStatus.failed);
    expect(local.statuses['op-2'], isNull); // Held back, never sent.
    expect(local.statuses['op-3'], OutboxStatus.done);
    expect(report.pushedCount, 1);
    expect(report.failedOpCount, 1);
    expect(report.newCursorSeq, 15);
  });

  test('network error restores op to pending and stops before pull', () async {
    local.cursor = 7;
    local.ops.addAll([
      const OutboxOpRecord(
        operationId: 'op-1',
        seqOrder: 1,
        rpcName: SyncRpcNames.upsertCustomer,
        payload: {},
        writes: {'customer:c1'},
        needs: {},
        status: OutboxStatus.pending,
      ),
      const OutboxOpRecord(
        operationId: 'op-2',
        seqOrder: 2,
        rpcName: SyncRpcNames.upsertCustomer,
        payload: {},
        writes: {'customer:c2'},
        needs: {},
        status: OutboxStatus.pending,
      ),
    ]);
    remote.errorsByOpId['op-1'] = const NoInternetError();

    final result = await engine.syncNow(orgId: 'org-1');
    final report = result.dataOrNull!;

    expect(remote.executedOpIds, ['op-1']);
    expect(local.statuses['op-1'], OutboxStatus.pending);
    expect(report.stoppedByError, isA<NoInternetError>());
    expect(report.newCursorSeq, 7);
    expect(local.events, isEmpty);
  });

  test('pull cursor does not advance when applying pulled rows fails', () async {
    local.cursor = 5;
    local.throwOnApply = true;
    remote.batchToReturn = const PullChangesBatch(
      upToSeq: 20,
      rowsByTable: {
        SyncTableNames.customers: [
          {'id': 'c1'},
        ],
      },
    );

    final result = await engine.syncNow(orgId: 'org-1');

    expect(result.isFailure, isTrue);
    expect(local.cursor, 5);
  });
}
