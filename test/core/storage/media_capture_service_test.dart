import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:suits_store/core/database/app_database.dart';
import 'package:suits_store/core/database/drift_transaction_runner.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/errors/app_error.dart';
import 'package:suits_store/core/errors/result.dart';
import 'package:suits_store/core/storage/media_capture_models.dart';
import 'package:suits_store/core/storage/media_capture_service_impl.dart';
import 'package:suits_store/core/storage/media_image_compressor.dart';
import 'package:suits_store/core/storage/storage_constants.dart';
import 'package:suits_store/core/sync/outbox_writer.dart';
import 'package:suits_store/core/sync/sync_metadata.dart';
import 'package:suits_store/features/attachments/data/datasources/attachment_local_datasource_impl.dart';
import 'package:suits_store/features/attachments/data/repositories/attachment_repository_impl.dart';
import 'package:suits_store/features/attachments/domain/usecases/record_attachment_usecase.dart';

Uint8List _makePng(int width, int height) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(30, 60, 120));
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  test('compressImageBytes resizes oversized images and keeps smaller ones', () {
    final large = _makePng(2400, 1200);
    final compressed = compressImageBytes(
      large,
      maxLongEdge: MediaPreset.productPhoto.maxLongEdge,
      jpegQuality: MediaPreset.productPhoto.jpegQuality,
    );
    expect(compressed.width, 1200);
    expect(compressed.height, 600);
    expect(compressed.mimeType, 'image/jpeg');
    expect(compressed.byteSize, compressed.bytes.length);

    final small = _makePng(400, 300);
    final kept = compressImageBytes(
      small,
      maxLongEdge: MediaPreset.idCard.maxLongEdge,
      jpegQuality: MediaPreset.idCard.jpegQuality,
    );
    expect(kept.width, 400);
    expect(kept.height, 300);

    expect(
      () => compressImageBytes(
        Uint8List.fromList([1, 2, 3, 4]),
        maxLongEdge: 1200,
        jpegQuality: 80,
      ),
      throwsFormatException,
    );
  });

  test('saveCompressedImage persists file, attachment metadata, and upload queue',
      () async {
    final db = AppDatabase.inMemory();
    final tempDir = await Directory.systemTemp.createTemp('erp_media_test_');
    addTearDown(() async {
      await db.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    const orgId = '00000000-0000-4000-8000-000000000001';
    const branchId = '00000000-0000-4000-8000-000000000010';
    const empId = '00000000-0000-4000-8000-000000000020';
    const deviceId = '00000000-0000-4000-8000-000000000030';
    const variantId = '00000000-0000-4000-8000-000000000050';
    final now = DateTime.utc(2027, 1, 2).toIso8601String();

    await db.into(db.organizations).insert(
          OrganizationsCompanion.insert(
            id: orgId,
            name: 'Five Star',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.branches).insert(
          BranchesCompanion.insert(
            id: branchId,
            orgId: orgId,
            name: 'Main',
            branchNum: 1,
            createdAt: now,
            editedAt: now,
          ),
        );

    final repo = AttachmentRepositoryImpl(
      DriftTransactionRunner(db),
      AttachmentLocalDataSourceImpl(db.attachmentDao),
      OutboxWriter(db),
    );
    final service = MediaCaptureServiceImpl(
      recordAttachment: RecordAttachmentUseCase(repo),
      supportDirectoryProvider: () async => tempDir,
    );

    const actor = ActingContext(
      orgId: orgId,
      branchId: branchId,
      employeeId: empId,
      deviceId: deviceId,
    );

    final result = await service.saveCompressedImage(
      croppedBytes: _makePng(1600, 1600),
      preset: MediaPreset.productPhoto,
      actor: actor,
      ownerType: AttachmentOwnerTypes.productVariant,
      ownerId: variantId,
      purpose: AttachmentPurposes.productPhoto,
      branchScoped: false,
    );

    expect(result, isA<Success<SavedMediaAttachment>>());
    final saved = (result as Success<SavedMediaAttachment>).data;
    expect(await File(saved.localPath).exists(), isTrue);
    expect(saved.localPath, contains('attachments/$orgId/product_variant/'));

    final metadataRows = await db.select(db.attachments).get();
    expect(metadataRows, hasLength(1));
    expect(metadataRows.single.id, saved.attachmentId);
    expect(metadataRows.single.ownerType, AttachmentOwnerTypes.productVariant);
    expect(metadataRows.single.purpose, AttachmentPurposes.productPhoto);
    expect(metadataRows.single.branchId, isNull);

    final queueRows = await db.select(db.localAttachmentFiles).get();
    expect(queueRows, hasLength(1));
    expect(queueRows.single.attachmentId, saved.attachmentId);
    expect(queueRows.single.uploadStatus, AttachmentUploadStatus.pending.dbValue);

    final badResult = await service.saveCompressedImage(
      croppedBytes: Uint8List.fromList([0, 1, 2]),
      preset: MediaPreset.idCard,
      actor: actor,
      ownerType: AttachmentOwnerTypes.customer,
      ownerId: variantId,
      purpose: AttachmentPurposes.nationalIdFront,
      branchScoped: false,
    );
    expect(badResult, isA<Failure<SavedMediaAttachment>>());
    expect((badResult as Failure).error, LocalError.media);
  });
}

