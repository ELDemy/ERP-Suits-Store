import 'dart:io';

/// Direct HTTP PUT/GET transport for presigned object-storage URLs.
abstract interface class AttachmentTransferClient {
  Future<void> uploadFile({
    required Uri uploadUrl,
    required File file,
    required String contentType,
  });

  Future<void> downloadToFile({
    required Uri downloadUrl,
    required File destination,
  });
}
