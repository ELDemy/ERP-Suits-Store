import '../../../../core/errors/app_error.dart';
import '../../../../core/sync/sync_models.dart';
import '../../domain/entities/full_sync_report.dart';

sealed class SyncStatusState {
  const SyncStatusState();
}

final class SyncStatusLoadingState extends SyncStatusState {
  const SyncStatusLoadingState();
}

final class SyncStatusIdleState extends SyncStatusState {
  const SyncStatusIdleState({
    required this.snapshot,
    this.lastReport,
    this.error,
  });

  final SyncStatusSnapshot snapshot;
  final FullSyncReport? lastReport;
  final AppError? error;
}

final class SyncStatusSyncingState extends SyncStatusState {
  const SyncStatusSyncingState({required this.snapshot});

  final SyncStatusSnapshot snapshot;
}

