import '../../domain/entities/auth_entities.dart';

final class StoredVerifierRecord {
  const StoredVerifierRecord({
    required this.employeeId,
    required this.deviceId,
    required this.secretHash,
    required this.saltHex,
    required this.updatedAtIso,
  });

  final String employeeId;
  final String deviceId;
  final String secretHash;
  final String saltHex;
  final String updatedAtIso;
}

abstract interface class AuthLocalDataSource {
  Future<String> getOrCreateDeviceId();

  Future<void> cacheEmployee(ActiveEmployeeEntity employee, {String? email});

  Future<ActiveEmployeeEntity?> getCachedEmployeeById(String employeeId);

  Future<ActiveEmployeeEntity?> findEmployeeByUsername(String username);

  Future<ActiveEmployeeEntity?> findEmployeeByEmail(String email);

  Future<ActiveEmployeeEntity?> findEmployeeByAuthUserId(String authUserId);

  Future<String?> getActiveEmployeeId();

  Future<void> setActiveEmployeeId(String? employeeId);

  Future<String?> getCachedEmailForEmployee(String employeeId);

  Future<StoredVerifierRecord?> getVerifier({
    required String employeeId,
    required String deviceId,
  });

  Future<void> saveVerifier(StoredVerifierRecord record);

  Future<int> getFailedAttempts(String identifier);

  Future<DateTime?> getCooldownUntil(String identifier);

  Future<void> recordFailedAttempt({
    required String identifier,
    required int count,
    DateTime? cooldownUntil,
  });

  Future<void> clearLockout(String identifier);
}
