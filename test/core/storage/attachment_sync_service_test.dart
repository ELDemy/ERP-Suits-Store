import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/errors/errors.dart';
import 'package:suits_store/core/storage/attachment_metadata_lookup.dart';
import 'package:suits_store/core/storage/attachment_presign_service.dart';
import 'package:suits_store/core/storage/attachment_sync_service.dart';
import 'package:suits_store/core/storage/attachment_transfer_client.dart';
import 'package:suits_store/core/storage/storage_constants.dart';
import 'package:suits_store/core/sync/sync_metadata.dart';
import 'package:suits_store/features/attachments/domain/entities/attachment_entity.dart';
import 'package:suits_store/features/attachments/domain/params/attachment_params.dart';
import 'package:suits_store/features/attachments/domain/repositories/attachment_repository.dart';

class _FakeAttachmentRepo implements AttachmentRepository {
  final List<LocalAttachmentFileEntity> pending = [];
  final List<UpdateAttachmentUploadStatusParams> updates = [];

  @override
  Future<Result<AttachmentEntity>> recordAttachment(
    ActingContext actor,
    RecordAttachmentParams params,
  ) =>
      throw UnimplementedError();

  @override
  Future<Result<List<LocalAttachmentFileEntity>>> getPendingUploads() async =>
      Success(List.of(pending));

  @override
  Future<Result<void>> updateUploadStatus(
    UpdateAttachmentUploadStatusParams params,
  ) async {
    updates.add(params);
    return const Success(null);
  }
}

class _FakeMetadataLookup implements AttachmentMetadataLookup {
  final Map<String, AttachmentEntity> rows = {};

  @override
  Future<AttachmentEntity?> findById(String attachmentId) async =>
      rows[attachmentId];
}

class _FakePresignService implements AttachmentPresignService {
  Object? errorToThrow;
  String? lastStoragePath;

  @override
  Future<PresignedAttachmentUrl> requestUploadUrl({
    required String ownerType,
    required String purpose,
    required String storagePath,
    required String contentType,
    String? branchId,
  }) async {
    lastStoragePath = storagePath;
    if (errorToThrow != null) throw errorToThrow!;
    return PresignedAttachmentUrl(
      url: Uri.parse('https://s3.eu-central-003.backblazeb2.com/test'),
      method: 'PUT',
      bucket: 'five-star-ids',
      storagePath: storagePath,
      expiresInSeconds: 300,
    );
  }

  @override
  Future<PresignedAttachmentUrl> requestDownloadUrl({
    required String ownerType,
    required String purpose,
    required String storagePath,
    String? branchId,
  }) =>
      throw UnimplementedError();
}

class _FakeTransferClient implements AttachmentTransferClient {
  int uploadCalls = 0;

  @override
  Future<void> uploadFile({
    required Uri uploadUrl,
    required File file,
    required String contentType,
  }) async {
    uploadCalls++;
  }

  @override
  Future<void> downloadToFile({
    required Uri downloadUrl,
    required File destination,
  }) =>
      throw UnimplementedError();
}

void main() {
  late Directory tempDir;
  late File tempFile;
  late _FakeAttachmentRepo repo;
  late _FakeMetadataLookup lookup;
  late _FakePresignService presign;
  late _FakeTransferClient transfer;
  late AttachmentSyncService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('suits_store_attach_test');
    tempFile = File('${tempDir.path}/id.webp');
    await tempFile.writeAsBytes([1, 2, 3, 4]);

    repo = _FakeAttachmentRepo();
    lookup = _FakeMetadataLookup();
    presign = _FakePresignService();
    transfer = _FakeTransferClient();
    service = AttachmentSyncService(
      repository: repo,
      metadataLookup: lookup,
      presignService: presign,
      transferClient: transfer,
      clock: () => DateTime.utc(2026, 12, 29, 18, 0),
    );

    lookup.rows['att-1'] = const AttachmentEntity(
      id: 'att-1',
      orgId: 'org-1',
      ownerType: AttachmentOwnerTypes.customer,
      ownerId: 'cust-1',
      purpose: AttachmentPurposes.nationalIdFront,
      mimeType: 'image/webp',
      byteSize: 4,
      createdAt: '2026-12-29T18:00:00Z',
      editedAt: '2026-12-29T18:00:00Z',
    );
    repo.pending.add(
      LocalAttachmentFileEntity(
        attachmentId: 'att-1',
        localPath: tempFile.path,
        uploadStatus: AttachmentUploadStatus.pending,
        updatedAt: '2026-12-29T18:00:00Z',
      ),
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('uploads file and stores relative storage_path on success', () async {
    final result = await service.uploadPending();
    final report = result.dataOrNull!;

    expect(report.uploadedCount, 1);
    expect(report.failedCount, 0);
    expect(transfer.uploadCalls, 1);
    expect(presign.lastStoragePath, 'org-1/customer/att-1.webp');
    expect(repo.updates.last.status, AttachmentUploadStatus.uploaded);
    expect(repo.updates.last.storagePath, 'org-1/customer/att-1.webp');
    expect(await tempFile.exists(), isTrue);
  });

  test('marks failed and keeps local file on network error', () async {
    presign.errorToThrow = const NoInternetError();

    final result = await service.uploadPending();
    final report = result.dataOrNull!;

    expect(report.uploadedCount, 0);
    expect(report.failedCount, 1);
    expect(transfer.uploadCalls, 0);
    expect(repo.updates.last.status, AttachmentUploadStatus.failed);
    expect(repo.updates.last.lastError, 'no_internet');
    expect(await tempFile.exists(), isTrue);
  });
}
