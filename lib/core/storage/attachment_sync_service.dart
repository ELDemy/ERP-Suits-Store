import 'dart:io';

import '../../features/attachments/domain/params/attachment_params.dart';
import '../../features/attachments/domain/repositories/attachment_repository.dart';
import '../domain/erp_enums.dart';
import '../errors/errors.dart';
import 'attachment_metadata_lookup.dart';
import 'attachment_presign_service.dart';
import 'attachment_transfer_client.dart';
import 'storage_constants.dart';

/// Outcome of one retryable attachment upload queue run.
final class AttachmentUploadReport {
  const AttachmentUploadReport({
    required this.uploadedCount,
    required this.failedCount,
  });

  final int uploadedCount;
  final int failedCount;
}

/// Processes `local_attachment_files` (`pending` / `failed`) by requesting a
/// short-lived presigned PUT URL from Supabase and uploading directly to B2.
///
/// Local files are ALWAYS kept until upload succeeds cleanly.
class AttachmentSyncService {
  AttachmentSyncService({
    required AttachmentRepository repository,
    required AttachmentMetadataLookup metadataLookup,
    required AttachmentPresignService presignService,
    required AttachmentTransferClient transferClient,
    DateTime Function()? clock,
  })  : _repository = repository,
        _metadataLookup = metadataLookup,
        _presignService = presignService,
        _transferClient = transferClient,
        _clock = clock ?? DateTime.now;

  final AttachmentRepository _repository;
  final AttachmentMetadataLookup _metadataLookup;
  final AttachmentPresignService _presignService;
  final AttachmentTransferClient _transferClient;
  final DateTime Function() _clock;

  Future<Result<AttachmentUploadReport>> uploadPending() => safeCall(() async {
        final pendingResult = await _repository.getPendingUploads();
        final pending = switch (pendingResult) {
          Success(:final data) => data,
          Failure(:final error) => throw error,
        };

        var uploadedCount = 0;
        var failedCount = 0;

        for (final localFile in pending) {
          final nowIso = _clock().toUtc().toIso8601String();
          final metadata =
              await _metadataLookup.findById(localFile.attachmentId);
          if (metadata == null) {
            await _markFailed(localFile.attachmentId, 'metadata_missing', nowIso);
            failedCount++;
            continue;
          }

          final file = File(localFile.localPath);
          if (!await file.exists()) {
            await _markFailed(localFile.attachmentId, 'local_file_missing', nowIso);
            failedCount++;
            continue;
          }

          await _repository.updateUploadStatus(
            UpdateAttachmentUploadStatusParams(
              attachmentId: localFile.attachmentId,
              status: AttachmentUploadStatus.uploading,
              updatedAtIso: nowIso,
            ),
          );

          final storagePath = metadata.storagePath ??
              buildAttachmentStoragePath(
                orgId: metadata.orgId,
                ownerType: metadata.ownerType,
                attachmentId: metadata.id,
                mimeType: metadata.mimeType,
              );

          try {
            final presigned = await _presignService.requestUploadUrl(
              ownerType: metadata.ownerType,
              purpose: metadata.purpose,
              storagePath: storagePath,
              contentType: metadata.mimeType,
              branchId: metadata.branchId,
            );
            await _transferClient.uploadFile(
              uploadUrl: presigned.url,
              file: file,
              contentType: metadata.mimeType,
            );
            await _repository.updateUploadStatus(
              UpdateAttachmentUploadStatusParams(
                attachmentId: localFile.attachmentId,
                status: AttachmentUploadStatus.uploaded,
                storagePath: storagePath,
                updatedAtIso: _clock().toUtc().toIso8601String(),
              ),
            );
            uploadedCount++;
          } catch (error) {
            final appError = mapExceptionToAppError(error);
            await _markFailed(
              localFile.attachmentId,
              _formatError(appError),
              _clock().toUtc().toIso8601String(),
            );
            failedCount++;
            if (appError is NoInternetError || appError is RequestTimeoutError) {
              break; // Retry remaining files once connectivity returns.
            }
          }
        }

        return AttachmentUploadReport(
          uploadedCount: uploadedCount,
          failedCount: failedCount,
        );
      });

  Future<void> _markFailed(String attachmentId, String error, String nowIso) =>
      _repository.updateUploadStatus(
        UpdateAttachmentUploadStatusParams(
          attachmentId: attachmentId,
          status: AttachmentUploadStatus.failed,
          lastError: error,
          updatedAtIso: nowIso,
        ),
      );

  String _formatError(AppError error) => switch (error) {
        HttpStatusError(:final statusCode, :final serverMessage) =>
          serverMessage == null || serverMessage.isEmpty
              ? 'http_$statusCode'
              : 'http_$statusCode:$serverMessage',
        NoInternetError() => 'no_internet',
        RequestTimeoutError() => 'timeout',
        SerializationError() => 'serialization_error',
        _ => error.runtimeType.toString(),
      };
}
