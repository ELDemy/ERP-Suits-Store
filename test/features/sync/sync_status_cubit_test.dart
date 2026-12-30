import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/errors/app_error.dart';
import 'package:suits_store/core/errors/result.dart';
import 'package:suits_store/core/storage/attachment_metadata_lookup.dart';
import 'package:suits_store/core/storage/attachment_presign_service.dart';
import 'package:suits_store/core/storage/attachment_sync_service.dart';
import 'package:suits_store/core/storage/attachment_transfer_client.dart';
import 'package:suits_store/core/sync/sync_engine.dart';
import 'package:suits_store/core/sync/sync_local_store.dart';
import 'package:suits_store/core/sync/sync_metadata.dart';
import 'package:suits_store/core/sync/sync_models.dart';
import 'package:suits_store/core/sync/sync_remote_datasource.dart';
import 'package:suits_store/features/attachments/domain/entities/attachment_entity.dart';
import 'package:suits_store/features/attachments/domain/params/attachment_params.dart';
import 'package:suits_store/features/attachments/domain/repositories/attachment_repository.dart';
import 'package:suits_store/features/sync/domain/usecases/get_sync_status_usecase.dart';
import 'package:suits_store/features/sync/domain/usecases/register_device_usecase.dart';
import 'package:suits_store/features/sync/domain/usecases/run_full_sync_usecase.dart';
import 'package:suits_store/features/sync/presentation/cubit/sync_status_cubit.dart';
import 'package:suits_store/features/sync/presentation/cubit/sync_status_state.dart';

class _StubLocal implements SyncLocalStore {
  RegisteredDevice? registered;
  int cursor = 0;

  @override
  Future<int> getLastPulledSeq(String orgId) async => cursor;

  @override
  Future<SyncStatusSnapshot> getSyncSnapshot(String orgId) async =>
      SyncStatusSnapshot(
        isDeviceRegistered: registered != null,
        deviceId: registered?.id,
        deviceNum: registered?.deviceNum,
        lastPulledSeq: cursor,
        pendingOutboxCount: 0,
        failedOutboxCount: 0,
        pendingAttachmentCount: 0,
      );

  @override
  Future<void> saveRegisteredDevice(RegisteredDevice device) async {
    registered = device;
  }

  @override
  Future<List<OutboxOpRecord>> loadOutboxOps() async => const [];

  @override
  Future<void> updateOutboxStatus({
    required String operationId,
    required OutboxStatus status,
    String? lastError,
  }) async {}

  @override
  Future<void> applyPulledBatch({
    required String orgId,
    required PullChangesBatch batch,
    required String syncedAtIso,
  }) async {
    cursor = batch.upToSeq;
  }
}

class _StubRemote implements SyncRemoteDataSource {
  @override
  Future<RegisteredDevice> registerDevice({
    required String deviceId,
    required String name,
    required DevicePlatform platform,
  }) async =>
      RegisteredDevice(
        id: deviceId,
        orgId: 'org-1',
        deviceNum: 3,
        name: name,
        platform: platform,
        isRevoked: false,
        registeredAt: '2026-12-30T10:00:00Z',
      );

  @override
  Future<SyncPushResult> executeOperation({
    required String operationId,
    required String rpcName,
    required Map<String, Object?> payload,
  }) async =>
      const SyncPushResult(applied: true, syncSeq: 1);

  @override
  Future<PullChangesBatch> pullChanges({
    required int lastPulledSeq,
    String? branchId,
  }) async =>
      const PullChangesBatch(
        upToSeq: 7,
        rowsByTable: {
          'customers': [
            {'id': 'c1'},
            {'id': 'c2'},
          ],
        },
      );
}

class _StubAttachmentSyncService extends AttachmentSyncService {
  _StubAttachmentSyncService(this._report)
      : super(
          repository: _EmptyAttachmentRepo(),
          metadataLookup: _EmptyMetadataLookup(),
          presignService: _EmptyPresign(),
          transferClient: _EmptyTransfer(),
        );

  final AttachmentUploadReport _report;
  int calls = 0;

  @override
  Future<Result<AttachmentUploadReport>> uploadPending() async {
    calls++;
    return Success(_report);
  }
}

class _EmptyAttachmentRepo implements AttachmentRepository {
  @override
  Future<Result<List<LocalAttachmentFileEntity>>> getPendingUploads() async =>
      const Success([]);

  @override
  Future<Result<AttachmentEntity>> recordAttachment(
    ActingContext actor,
    RecordAttachmentParams params,
  ) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateUploadStatus(
    UpdateAttachmentUploadStatusParams params,
  ) =>
      throw UnimplementedError();
}

class _EmptyMetadataLookup implements AttachmentMetadataLookup {
  @override
  Future<AttachmentEntity?> findById(String attachmentId) async => null;
}

class _EmptyPresign implements AttachmentPresignService {
  @override
  Future<PresignedAttachmentUrl> requestDownloadUrl({
    required String ownerType,
    required String purpose,
    required String storagePath,
    String? branchId,
  }) =>
      throw UnimplementedError();

  @override
  Future<PresignedAttachmentUrl> requestUploadUrl({
    required String ownerType,
    required String purpose,
    required String storagePath,
    required String contentType,
    String? branchId,
  }) =>
      throw UnimplementedError();
}

class _EmptyTransfer implements AttachmentTransferClient {
  @override
  Future<void> downloadToFile({
    required Uri downloadUrl,
    required File destination,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> uploadFile({
    required Uri uploadUrl,
    required File file,
    required String contentType,
  }) =>
      throw UnimplementedError();
}

void main() {
  test('SyncStatusCubit registers device and runs DB + attachment sync',
      () async {
    final local = _StubLocal();
    final remote = _StubRemote();
    final engine = SyncEngine(remote: remote, local: local);
    final attachments = _StubAttachmentSyncService(
      const AttachmentUploadReport(uploadedCount: 2, failedCount: 0),
    );
    final cubit = SyncStatusCubit(
      getSyncStatus: GetSyncStatusUseCase(local),
      registerDevice: RegisterDeviceUseCase(engine),
      runFullSync: RunFullSyncUseCase(
        syncEngine: engine,
        attachmentSyncService: attachments,
      ),
    );

    await cubit.registerDevice(
      orgId: 'org-1',
      deviceId: 'dev-1',
      name: 'Main PC',
      platform: DevicePlatform.windows,
    );
    final afterRegister = cubit.state as SyncStatusIdleState;
    expect(afterRegister.snapshot.isDeviceRegistered, isTrue);
    expect(afterRegister.snapshot.deviceNum, 3);
    expect(afterRegister.error, isNull);

    await cubit.syncNow(orgId: 'org-1', branchId: 'br-1');
    final afterSync = cubit.state as SyncStatusIdleState;
    expect(attachments.calls, 1);
    expect(afterSync.lastReport?.pulledRowCount, 2);
    expect(afterSync.lastReport?.uploadedFilesCount, 2);
    expect(afterSync.snapshot.lastPulledSeq, 7);
    expect(afterSync.error, isNull);
  });

  test('SyncStatusCubit reports SyncNotConfiguredError when remote missing',
      () async {
    final local = _StubLocal();
    final cubit = SyncStatusCubit(
      getSyncStatus: GetSyncStatusUseCase(local),
      registerDevice: const RegisterDeviceUseCase(null),
      runFullSync: const RunFullSyncUseCase(
        syncEngine: null,
        attachmentSyncService: null,
      ),
    );

    await cubit.syncNow(orgId: 'org-1');
    final state = cubit.state as SyncStatusIdleState;
    expect(state.error, isA<SyncNotConfiguredError>());
  });
}
