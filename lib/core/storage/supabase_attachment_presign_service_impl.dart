import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors/app_error.dart';
import 'attachment_presign_service.dart';
import 'storage_constants.dart';

/// [AttachmentPresignService] calling the `storage-presign` Supabase Edge Function.
class SupabaseAttachmentPresignServiceImpl implements AttachmentPresignService {
  const SupabaseAttachmentPresignServiceImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<PresignedAttachmentUrl> requestUploadUrl({
    required String ownerType,
    required String purpose,
    required String storagePath,
    required String contentType,
    String? branchId,
  }) =>
      _invoke({
        StoragePayloadKeys.action: StoragePayloadKeys.actionUpload,
        StoragePayloadKeys.ownerType: ownerType,
        StoragePayloadKeys.purpose: purpose,
        StoragePayloadKeys.storagePath: storagePath,
        StoragePayloadKeys.contentType: contentType,
        if (branchId != null) StoragePayloadKeys.branchId: branchId,
      });

  @override
  Future<PresignedAttachmentUrl> requestDownloadUrl({
    required String ownerType,
    required String purpose,
    required String storagePath,
    String? branchId,
  }) =>
      _invoke({
        StoragePayloadKeys.action: StoragePayloadKeys.actionDownload,
        StoragePayloadKeys.ownerType: ownerType,
        StoragePayloadKeys.purpose: purpose,
        StoragePayloadKeys.storagePath: storagePath,
        if (branchId != null) StoragePayloadKeys.branchId: branchId,
      });

  Future<PresignedAttachmentUrl> _invoke(Map<String, Object?> body) async {
    try {
      final response = await _client.functions.invoke(
        StorageFunctionNames.storagePresign,
        body: body,
      );
      if (response.status < 200 || response.status >= 300) {
        throw HttpStatusError(
          statusCode: response.status,
          serverMessage: response.data?.toString(),
        );
      }
      final data = response.data;
      if (data is! Map) {
        throw const SerializationError();
      }
      final urlString = data[StoragePayloadKeys.url];
      final method = data[StoragePayloadKeys.method];
      final bucket = data[StoragePayloadKeys.bucket];
      final storagePath = data[StoragePayloadKeys.storagePath];
      final expiresIn = data[StoragePayloadKeys.expiresIn];
      if (urlString is! String ||
          method is! String ||
          bucket is! String ||
          storagePath is! String ||
          expiresIn is! num) {
        throw const SerializationError();
      }
      return PresignedAttachmentUrl(
        url: Uri.parse(urlString),
        method: method,
        bucket: bucket,
        storagePath: storagePath,
        expiresInSeconds: expiresIn.toInt(),
      );
    } on FunctionException catch (error) {
      throw HttpStatusError(
        statusCode: error.status,
        serverMessage: error.details?.toString() ?? error.reasonPhrase,
      );
    }
  }
}
