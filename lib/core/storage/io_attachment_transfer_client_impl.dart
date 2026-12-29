import 'dart:io';

import '../errors/app_error.dart';
import 'attachment_transfer_client.dart';

/// [AttachmentTransferClient] backed by `dart:io` [HttpClient] (no extra packages).
class IoAttachmentTransferClientImpl implements AttachmentTransferClient {
  IoAttachmentTransferClientImpl({
    HttpClient Function()? clientFactory,
    Duration timeout = const Duration(seconds: 60),
  })  : _clientFactory = clientFactory ?? HttpClient.new,
        _timeout = timeout;

  final HttpClient Function() _clientFactory;
  final Duration _timeout;

  @override
  Future<void> uploadFile({
    required Uri uploadUrl,
    required File file,
    required String contentType,
  }) async {
    if (!await file.exists()) {
      throw LocalError.media;
    }
    final client = _clientFactory();
    try {
      final length = await file.length();
      final request = await client.putUrl(uploadUrl).timeout(_timeout);
      request.headers.set(HttpHeaders.contentTypeHeader, contentType);
      request.contentLength = length;
      await request.addStream(file.openRead());
      final response = await request.close().timeout(_timeout);
      await response.drain<void>();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpStatusError(statusCode: response.statusCode);
      }
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<void> downloadToFile({
    required Uri downloadUrl,
    required File destination,
  }) async {
    final client = _clientFactory();
    final tempFile = File('${destination.path}.tmp');
    try {
      final request = await client.getUrl(downloadUrl).timeout(_timeout);
      final response = await request.close().timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.drain<void>();
        throw HttpStatusError(statusCode: response.statusCode);
      }
      await destination.parent.create(recursive: true);
      final sink = tempFile.openWrite();
      try {
        await response.pipe(sink);
      } catch (_) {
        await sink.close();
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
        rethrow;
      }
      if (await destination.exists()) {
        await destination.delete();
      }
      await tempFile.rename(destination.path);
    } finally {
      client.close(force: true);
    }
  }
}
