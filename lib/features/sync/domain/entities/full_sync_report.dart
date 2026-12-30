import '../../../../core/errors/app_error.dart';

/// Combined outcome of pushing/pulling Drift records and uploading pending
/// attachment files to Backblaze B2 via `storage-presign`.
final class FullSyncReport {
  const FullSyncReport({
    required this.pushedCount,
    required this.failedOpCount,
    required this.pulledRowCount,
    required this.newCursorSeq,
    required this.uploadedFilesCount,
    required this.failedFilesCount,
    this.stoppedByError,
  });

  final int pushedCount;
  final int failedOpCount;
  final int pulledRowCount;
  final int newCursorSeq;
  final int uploadedFilesCount;
  final int failedFilesCount;
  final AppError? stoppedByError;
}

