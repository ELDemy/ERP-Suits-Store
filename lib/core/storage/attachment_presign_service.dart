/// Short-lived presigned URL returned by the `storage-presign` Edge Function.
final class PresignedAttachmentUrl {
  const PresignedAttachmentUrl({
    required this.url,
    required this.method,
    required this.bucket,
    required this.storagePath,
    required this.expiresInSeconds,
  });

  final Uri url;
  final String method;
  final String bucket;
  final String storagePath;
  final int expiresInSeconds;
}

/// Contract for requesting short-lived upload/download URLs without embedding
/// Backblaze B2 credentials in the Flutter client.
abstract interface class AttachmentPresignService {
  Future<PresignedAttachmentUrl> requestUploadUrl({
    required String ownerType,
    required String purpose,
    required String storagePath,
    required String contentType,
    String? branchId,
  });

  Future<PresignedAttachmentUrl> requestDownloadUrl({
    required String ownerType,
    required String purpose,
    required String storagePath,
    String? branchId,
  });
}
