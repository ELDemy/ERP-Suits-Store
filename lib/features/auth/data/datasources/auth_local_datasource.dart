import '../../domain/entities/auth_entities.dart';

final class StoredPinRecord {
  const StoredPinRecord({
    required this.employeeId,
    required this.deviceId,
    required this.pinHash,
    required this.saltHex,
    required this.updatedAtIso,
  });

  final String employeeId;
  final String deviceId;
  final String pinHash;
  final String saltHex;
  final String updatedAtIso;
}

abstract interface class AuthLocalDataSource {
  Future<String> getOrCreateDeviceId();

  Future<void> cacheEmployee(ActiveEmployeeEntity employee, {String? email});

  Future<ActiveEmployeeEntity?> getCachedEmployeeById(String employeeId);

  Future<ActiveEmployeeEntity?> findEmployeeByUsername(String username);

  Future<ActiveEmployeeEntity?> findEmployeeByAuthUserId(String authUserId);

  Future<String?> getActiveEmployeeId();

  Future<void> setActiveEmployeeId(String? employeeId);

  Future<String?> getCachedEmailForEmployee(String employeeId);

  Future<StoredPinRecord?> getPin({
    required String employeeId,
    required String deviceId,
  });

  Future<void> savePin(
    StoredPinRecord record, {
    required String orgId,
  });

  Future<int> getFailedPinAttempts(String username);

  Future<DateTime?> getPinCooldownUntil(String username);

  Future<void> recordFailedPinAttempt({
    required String username,
    required int count,
    DateTime? cooldownUntil,
  });

  Future<void> clearPinLockout(String username);
}

