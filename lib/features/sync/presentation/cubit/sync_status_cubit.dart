import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/domain/erp_enums.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_models.dart';
import '../../domain/usecases/get_sync_status_usecase.dart';
import '../../domain/usecases/register_device_usecase.dart';
import '../../domain/usecases/run_full_sync_usecase.dart';
import 'sync_status_state.dart';

class SyncStatusCubit extends Cubit<SyncStatusState> {
  SyncStatusCubit({
    required this._getSyncStatus,
    required this._registerDevice,
    required this._runFullSync,
  }) : super(const SyncStatusLoadingState());

  final GetSyncStatusUseCase _getSyncStatus;
  final RegisterDeviceUseCase _registerDevice;
  final RunFullSyncUseCase _runFullSync;

  SyncStatusSnapshot get _emptySnapshot => const SyncStatusSnapshot(
        isDeviceRegistered: false,
        lastPulledSeq: 0,
        pendingOutboxCount: 0,
        failedOutboxCount: 0,
        pendingAttachmentCount: 0,
      );

  SyncStatusSnapshot get _currentSnapshot => switch (state) {
        SyncStatusIdleState(:final snapshot) => snapshot,
        SyncStatusSyncingState(:final snapshot) => snapshot,
        SyncStatusLoadingState() => _emptySnapshot,
      };

  Future<void> load(String orgId) async {
    emit(const SyncStatusLoadingState());
    final snapshot = await _getSyncStatus(orgId);
    emit(SyncStatusIdleState(snapshot: snapshot));
  }

  Future<void> registerDevice({
    required String orgId,
    required String deviceId,
    required String name,
    required DevicePlatform platform,
  }) async {
    emit(SyncStatusSyncingState(snapshot: _currentSnapshot));
    final result = await _registerDevice(
      RegisterDeviceParams(
        deviceId: deviceId,
        name: name,
        platform: platform,
      ),
    );
    final snapshot = await _getSyncStatus(orgId);
    switch (result) {
      case Success():
        emit(SyncStatusIdleState(snapshot: snapshot));
      case Failure(:final error):
        emit(SyncStatusIdleState(snapshot: snapshot, error: error));
    }
  }

  Future<void> syncNow({
    required String orgId,
    String? branchId,
  }) async {
    emit(SyncStatusSyncingState(snapshot: _currentSnapshot));
    final result = await _runFullSync(
      RunFullSyncParams(orgId: orgId, branchId: branchId),
    );
    final snapshot = await _getSyncStatus(orgId);
    switch (result) {
      case Success(:final data):
        emit(
          SyncStatusIdleState(
            snapshot: snapshot,
            lastReport: data,
            error: data.stoppedByError,
          ),
        );
      case Failure(:final error):
        emit(SyncStatusIdleState(snapshot: snapshot, error: error));
    }
  }

  void reset() {
    emit(const SyncStatusLoadingState());
  }
}

