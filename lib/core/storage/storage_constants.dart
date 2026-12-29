/// Centralized constants for Backblaze B2 attachment storage, Edge Function
/// payloads, and local cache policy defaults.
library;

abstract final class AttachmentOwnerTypes {
  static const product = 'product';
  static const productVariant = 'product_variant';
  static const customer = 'customer';
  static const employee = 'employee';
  static const order = 'order';
  static const orderLine = 'order_line';
  static const pieceCheck = 'piece_check';
  static const tailoringJob = 'tailoring_job';
  static const laundryJob = 'laundry_job';
}

abstract final class AttachmentPurposes {
  static const productPhoto = 'product_photo';
  static const nationalIdFront = 'national_id_front';
  static const nationalIdBack = 'national_id_back';
  static const paperInvoice = 'paper_invoice';
  static const damageBefore = 'damage_before';
  static const damageAfter = 'damage_after';

  static const Set<String> nationalIdPurposes = {
    nationalIdFront,
    nationalIdBack,
  };
}

abstract final class StorageFunctionNames {
  static const storagePresign = 'storage-presign';
}

abstract final class StoragePayloadKeys {
  static const action = 'action';
  static const actionUpload = 'upload';
  static const actionDownload = 'download';
  static const ownerType = 'owner_type';
  static const purpose = 'purpose';
  static const storagePath = 'storage_path';
  static const branchId = 'branch_id';
  static const contentType = 'content_type';

  static const url = 'url';
  static const method = 'method';
  static const bucket = 'bucket';
  static const expiresIn = 'expires_in';
}

abstract final class AttachmentCacheDefaults {
  /// Confirmed: keep active customer ID photos cached locally for 30 days
  /// after their last action, then evict (re-download on demand later).
  static const Duration customerIdTtl = Duration(days: 30);

  /// Configurable default cap for total local attachment cache folder size.
  static const int maxCacheBytes = 500 * 1024 * 1024; // 500 MB
}

/// Builds the canonical relative object key stored in `attachments.storage_path`.
///
/// Never stores a full provider URL so switching storage providers later
/// requires zero database row updates.
String buildAttachmentStoragePath({
  required String orgId,
  required String ownerType,
  required String attachmentId,
  required String mimeType,
}) {
  final extension = switch (mimeType.trim().toLowerCase()) {
    'image/webp' => 'webp',
    'image/png' => 'png',
    'application/pdf' => 'pdf',
    _ => 'jpg',
  };
  return '$orgId/$ownerType/$attachmentId.$extension';
}
