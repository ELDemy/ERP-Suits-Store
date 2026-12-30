import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/storage/attachment_sync_service.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/sync/sync_models.dart';
import '../entities/full_sync_report.dart';

final class RunFullSyncParams {
  const RunFullSyncParams({
    required this.orgId,
    this.branchId,
  });

  final String orgId;
  final String? branchId;
}

/// Runs DB push+pull sync first, then uploads pending/failed attachments.
class RunFullSyncUseCase {
  const RunFullSyncUseCase({
    required this._syncEngine,
    required this._attachmentSyncService,
  });

  final SyncEngine? _syncEngine;
  final AttachmentSyncService? _attachmentSyncService;

  Future<Result<FullSyncReport>> call(RunFullSyncParams params) async {
    final engine = _syncEngine;
    if (engine == null) {
      return const Failure(SyncNotConfiguredError());
    }

    final dbResult = await engine.syncNow(
      orgId: params.orgId,
      branchId: params.branchId,
    );
    if (dbResult case Failure(:final error)) {
      return Failure(error);
    }

    final dbReport = (dbResult as Success<SyncCycleReport>).data;
    if (dbReport.stoppedByError != null) {
      return Success(
        FullSyncReport(
          pushedCount: dbReport.pushedCount,
          failedOpCount: dbReport.failedOpCount,
          pulledRowCount: dbReport.pulledRowCount,
          newCursorSeq: dbReport.newCursorSeq,
          uploadedFilesCount: 0,
          failedFilesCount: 0,
          stoppedByError: dbReport.stoppedByError,
        ),
      );
    }

    var uploadedFiles = 0;
    var failedFiles = 0;
    AppError? attachmentError;

    final attachmentService = _attachmentSyncService;
    if (attachmentService != null) {
      final uploadResult = await attachmentService.uploadPending();
      switch (uploadResult) {
        case Success(:final data):
          uploadedFiles = data.uploadedCount;
          failedFiles = data.failedCount;
        case Failure(:final error):
          attachmentError = error;
      }
    }

    return Success(
      FullSyncReport(
        pushedCount: dbReport.pushedCount,
        failedOpCount: dbReport.failedOpCount,
        pulledRowCount: dbReport.pulledRowCount,
        newCursorSeq: dbReport.newCursorSeq,
        uploadedFilesCount: uploadedFiles,
        failedFilesCount: failedFiles,
        stoppedByError: attachmentError,
      ),
    );
  }
}
