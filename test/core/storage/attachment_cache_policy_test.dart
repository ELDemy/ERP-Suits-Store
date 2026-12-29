import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/storage/attachment_cache_policy.dart';
import 'package:suits_store/core/storage/storage_constants.dart';

void main() {
  final now = DateTime.utc(2026, 12, 29, 12, 0);

  test('evicts uploaded customer IDs older than 30 days and keeps active ones',
      () {
    const policy = AttachmentCachePolicy();
    final evicted = policy.selectEvictions(
      now: now,
      entries: [
        CachedAttachmentEntry(
          attachmentId: 'cid-old',
          ownerType: AttachmentOwnerTypes.customer,
          purpose: AttachmentPurposes.nationalIdFront,
          uploadStatus: AttachmentUploadStatus.uploaded,
          byteSize: 300000,
          lastActionAt: now.subtract(const Duration(days: 31)),
          cachedAt: now.subtract(const Duration(days: 31)),
        ),
        CachedAttachmentEntry(
          attachmentId: 'cid-active',
          ownerType: AttachmentOwnerTypes.customer,
          purpose: AttachmentPurposes.nationalIdFront,
          uploadStatus: AttachmentUploadStatus.uploaded,
          byteSize: 300000,
          lastActionAt: now.subtract(const Duration(days: 10)),
          cachedAt: now.subtract(const Duration(days: 40)),
        ),
        CachedAttachmentEntry(
          attachmentId: 'cid-unsent',
          ownerType: AttachmentOwnerTypes.customer,
          purpose: AttachmentPurposes.nationalIdBack,
          uploadStatus: AttachmentUploadStatus.pending,
          byteSize: 300000,
          lastActionAt: now.subtract(const Duration(days: 60)),
          cachedAt: now.subtract(const Duration(days: 60)),
        ),
        CachedAttachmentEntry(
          attachmentId: 'prod-1',
          ownerType: AttachmentOwnerTypes.product,
          purpose: AttachmentPurposes.productPhoto,
          uploadStatus: AttachmentUploadStatus.uploaded,
          byteSize: 200000,
          lastActionAt: now.subtract(const Duration(days: 200)),
          cachedAt: now.subtract(const Duration(days: 200)),
        ),
      ],
    );

    expect(evicted, ['cid-old']);
  });

  test('evicts oldest uploaded non-product files FIFO when over maxCacheBytes',
      () {
    const policy = AttachmentCachePolicy(maxCacheBytes: 500);
    final evicted = policy.selectEvictions(
      now: now,
      entries: [
        CachedAttachmentEntry(
          attachmentId: 'inv-oldest',
          ownerType: AttachmentOwnerTypes.order,
          purpose: AttachmentPurposes.paperInvoice,
          uploadStatus: AttachmentUploadStatus.uploaded,
          byteSize: 250,
          lastActionAt: now,
          cachedAt: now.subtract(const Duration(days: 10)),
        ),
        CachedAttachmentEntry(
          attachmentId: 'inv-newer',
          ownerType: AttachmentOwnerTypes.order,
          purpose: AttachmentPurposes.paperInvoice,
          uploadStatus: AttachmentUploadStatus.uploaded,
          byteSize: 250,
          lastActionAt: now,
          cachedAt: now.subtract(const Duration(days: 2)),
        ),
        CachedAttachmentEntry(
          attachmentId: 'prod-1',
          ownerType: AttachmentOwnerTypes.product,
          purpose: AttachmentPurposes.productPhoto,
          uploadStatus: AttachmentUploadStatus.uploaded,
          byteSize: 200,
          lastActionAt: now,
          cachedAt: now.subtract(const Duration(days: 90)),
        ),
      ],
    );

    expect(evicted, ['inv-oldest']);
  });

  test('never evicts failed or pending uploads even when over cap', () {
    const policy = AttachmentCachePolicy(maxCacheBytes: 100);
    final evicted = policy.selectEvictions(
      now: now,
      entries: [
        CachedAttachmentEntry(
          attachmentId: 'pending-1',
          ownerType: AttachmentOwnerTypes.order,
          purpose: AttachmentPurposes.paperInvoice,
          uploadStatus: AttachmentUploadStatus.pending,
          byteSize: 500,
          lastActionAt: now.subtract(const Duration(days: 100)),
          cachedAt: now.subtract(const Duration(days: 100)),
        ),
        CachedAttachmentEntry(
          attachmentId: 'failed-1',
          ownerType: AttachmentOwnerTypes.customer,
          purpose: AttachmentPurposes.nationalIdFront,
          uploadStatus: AttachmentUploadStatus.failed,
          byteSize: 500,
          lastActionAt: now.subtract(const Duration(days: 100)),
          cachedAt: now.subtract(const Duration(days: 100)),
        ),
      ],
    );

    expect(evicted, isEmpty);
  });

  test('hasSpaceForWrite respects safety buffer', () {
    const policy = AttachmentCachePolicy();
    expect(
      policy.hasSpaceForWrite(
        incomingBytes: 300000,
        freeDiskBytes: 20 * 1024 * 1024,
      ),
      isFalse,
    );
    expect(
      policy.hasSpaceForWrite(
        incomingBytes: 300000,
        freeDiskBytes: 100 * 1024 * 1024,
      ),
      isTrue,
    );
  });
}
