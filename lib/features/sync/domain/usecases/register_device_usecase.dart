import '../../../../core/domain/erp_enums.dart';
import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/sync/sync_models.dart';

final class RegisterDeviceParams {
  const RegisterDeviceParams({
    required this.deviceId,
    required this.name,
    required this.platform,
  });

  final String deviceId;
  final String name;
  final DevicePlatform platform;
}

class RegisterDeviceUseCase {
  const RegisterDeviceUseCase(this._syncEngine);

  final SyncEngine? _syncEngine;

  Future<Result<RegisteredDevice>> call(RegisterDeviceParams params) async {
    final engine = _syncEngine;
    if (engine == null) {
      return const Failure(SyncNotConfiguredError());
    }
    final trimmedName = params.name.trim();
    if (trimmedName.isEmpty) {
      return const Failure(ValidationError.requiredField);
    }
    return engine.registerDevice(
      deviceId: params.deviceId,
      name: trimmedName,
      platform: params.platform,
    );
  }
}

