import '../domain/erp_enums.dart';
import 'storage_constants.dart';

/// Snapshot of one cached local attachment file evaluated by [AttachmentCachePolicy].
final class CachedAttachmentEntry {
  const CachedAttachmentEntry({
    required this.attachmentId,
    required this.ownerType,
    required this.purpose,
    required this.uploadStatus,
    required this.byteSize,
    required this.lastActionAt,
    required this.cachedAt,
  });

  final String attachmentId;
  final String ownerType;
  final String purpose;
  final AttachmentUploadStatus uploadStatus;
  final int byteSize;

  /// Latest business activity timestamp (e.g., customer's last order/visit)
  /// used to evaluate the 30-day TTL for customer ID photos.
  final DateTime lastActionAt;

  /// Local creation/download timestamp driving FIFO eviction order.
  final DateTime cachedAt;

  bool get isProductPhoto =>
      ownerType == AttachmentOwnerTypes.product ||
      ownerType == AttachmentOwnerTypes.productVariant;

  bool get isCustomerId =>
      ownerType == AttachmentOwnerTypes.customer &&
      AttachmentPurposes.nationalIdPurposes.contains(purpose);
}

/// Pure-Dart planner implementing the confirmed local cache eviction policy:
/// - Product photos stay cached locally (upload once, download once per device).
/// - Customer ID photos expire after [customerIdTtl] (confirmed default: 30 days)
///   since the customer's last action.
/// - When total cached bytes exceed [maxCacheBytes] (default: 500 MB), evict
///   the oldest already-uploaded non-product entries first (FIFO).
/// - **Safety invariant:** never evict an entry whose [uploadStatus] is not
///   [AttachmentUploadStatus.uploaded].
final class AttachmentCachePolicy {
  const AttachmentCachePolicy({
    this.customerIdTtl = AttachmentCacheDefaults.customerIdTtl,
    this.maxCacheBytes = AttachmentCacheDefaults.maxCacheBytes,
  });

  final Duration customerIdTtl;
  final int maxCacheBytes;

  /// Returns attachment IDs safe to delete from local device storage.
  List<String> selectEvictions({
    required Iterable<CachedAttachmentEntry> entries,
    required DateTime now,
    int? freeDiskBytes,
    int minFreeDiskBytes = 0,
  }) {
    final all = entries.toList(growable: false);
    final evictedIds = <String>{};
    var remainingBytes = all.fold<int>(0, (sum, e) => sum + e.byteSize);

    // 1. Evict expired, already-uploaded customer ID photos (> 30 days inactive).
    for (final entry in all) {
      if (entry.uploadStatus != AttachmentUploadStatus.uploaded) continue;
      if (!entry.isCustomerId) continue;
      if (now.difference(entry.lastActionAt) > customerIdTtl) {
        evictedIds.add(entry.attachmentId);
        remainingBytes -= entry.byteSize;
      }
    }

    // 2. Enforce max folder size cap (and optional low-disk-space headroom) FIFO.
    final diskDeficit =
        freeDiskBytes != null && freeDiskBytes < minFreeDiskBytes
            ? minFreeDiskBytes - freeDiskBytes
            : 0;
    final targetFreeBytes = diskDeficit;
    var freedForDisk = 0;

    bool needsMoreEviction() =>
        remainingBytes > maxCacheBytes || freedForDisk < targetFreeBytes;

    if (needsMoreEviction()) {
      // First pass: oldest uploaded non-product files (invoices, IDs, damage).
      final nonProduct = all
          .where(
            (e) =>
                e.uploadStatus == AttachmentUploadStatus.uploaded &&
                !evictedIds.contains(e.attachmentId) &&
                !e.isProductPhoto,
          )
          .toList()
        ..sort((a, b) => a.cachedAt.compareTo(b.cachedAt));

      for (final entry in nonProduct) {
        if (!needsMoreEviction()) break;
        evictedIds.add(entry.attachmentId);
        remainingBytes -= entry.byteSize;
        freedForDisk += entry.byteSize;
      }

      // Second pass (only if still over cap/low disk): oldest uploaded product photos.
      if (needsMoreEviction()) {
        final product = all
            .where(
              (e) =>
                  e.uploadStatus == AttachmentUploadStatus.uploaded &&
                  !evictedIds.contains(e.attachmentId) &&
                  e.isProductPhoto,
            )
            .toList()
          ..sort((a, b) => a.cachedAt.compareTo(b.cachedAt));

        for (final entry in product) {
          if (!needsMoreEviction()) break;
          evictedIds.add(entry.attachmentId);
          remainingBytes -= entry.byteSize;
          freedForDisk += entry.byteSize;
        }
      }
    }

    return evictedIds.toList(growable: false);
  }

  /// Returns whether saving [incomingBytes] fits within available device space.
  bool hasSpaceForWrite({
    required int incomingBytes,
    required int? freeDiskBytes,
    int reserveBytes = 50 * 1024 * 1024, // 50 MB safety buffer
  }) {
    if (freeDiskBytes == null) return true;
    return freeDiskBytes - incomingBytes >= reserveBytes;
  }
}
