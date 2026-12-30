import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/errors/app_error.dart';
import 'package:suits_store/core/errors/result.dart';
import 'package:suits_store/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:suits_store/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:suits_store/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:suits_store/features/auth/domain/entities/auth_entities.dart';
import 'package:suits_store/features/auth/domain/params/auth_params.dart';
import 'package:suits_store/features/auth/domain/services/pin_hasher.dart';

class _MemoryAuthLocal implements AuthLocalDataSource {
  String deviceId = 'dev-1';
  String? activeEmployeeId;
  final Map<String, ActiveEmployeeEntity> employees = {};
  final Map<String, String> emails = {};
  final Map<String, StoredPinRecord> pins = {};
  final Map<String, int> attempts = {};
  final Map<String, DateTime> cooldowns = {};

  @override
  Future<String> getOrCreateDeviceId() async => deviceId;

  @override
  Future<void> cacheEmployee(
    ActiveEmployeeEntity employee, {
    String? email,
  }) async {
    employees[employee.id] = employee;
    if (email != null) emails[employee.id] = email;
  }

  @override
  Future<ActiveEmployeeEntity?> getCachedEmployeeById(String employeeId) async =>
      employees[employeeId];

  @override
  Future<ActiveEmployeeEntity?> findEmployeeByUsername(String username) async {
    final norm = username.trim().toLowerCase();
    for (final emp in employees.values) {
      if (emp.username?.toLowerCase() == norm) return emp;
    }
    return null;
  }

  @override
  Future<ActiveEmployeeEntity?> findEmployeeByAuthUserId(
    String authUserId,
  ) async {
    for (final emp in employees.values) {
      if (emp.authUserId == authUserId) return emp;
    }
    return null;
  }

  @override
  Future<String?> getActiveEmployeeId() async => activeEmployeeId;

  @override
  Future<void> setActiveEmployeeId(String? employeeId) async {
    activeEmployeeId = employeeId;
  }

  @override
  Future<String?> getCachedEmailForEmployee(String employeeId) async =>
      emails[employeeId];

  @override
  Future<StoredPinRecord?> getPin({
    required String employeeId,
    required String deviceId,
  }) async =>
      pins['$employeeId|$deviceId'];

  @override
  Future<void> savePin(
    StoredPinRecord record, {
    required String orgId,
  }) async {
    pins['${record.employeeId}|${record.deviceId}'] = record;
  }

  @override
  Future<int> getFailedPinAttempts(String username) async =>
      attempts[username.toLowerCase()] ?? 0;

  @override
  Future<DateTime?> getPinCooldownUntil(String username) async =>
      cooldowns[username.toLowerCase()];

  @override
  Future<void> recordFailedPinAttempt({
    required String username,
    required int count,
    DateTime? cooldownUntil,
  }) async {
    final key = username.toLowerCase();
    attempts[key] = count;
    if (cooldownUntil != null) cooldowns[key] = cooldownUntil;
  }

  @override
  Future<void> clearPinLockout(String username) async {
    final key = username.toLowerCase();
    attempts.remove(key);
    cooldowns.remove(key);
  }
}

class _FakeAuthRemote implements AuthRemoteDataSource {
  SessionRefreshOutcome refreshOutcome = SessionRefreshOutcome.refreshed;
  int refreshCalls = 0;

  static const _employee = ActiveEmployeeEntity(
    id: 'emp-1',
    orgId: 'org-1',
    branchId: 'br-1',
    roleId: 'role-owner',
    name: 'Ahmed Owner',
    username: 'ahmed',
    authUserId: 'auth-1',
  );

  @override
  bool hasSession = true;

  @override
  String? get currentUserId => hasSession ? 'auth-1' : null;

  @override
  String? get currentUserEmail => hasSession ? 'ahmed@example.com' : null;

  @override
  Future<RemoteAuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async =>
      const RemoteAuthResult(
        employee: _employee,
        email: 'ahmed@example.com',
      );

  @override
  Future<RemoteAuthResult> signInWithUsername({
    required String username,
    required String password,
  }) async =>
      const RemoteAuthResult(
        employee: _employee,
        email: 'ahmed@example.com',
      );

  @override
  Future<ActiveEmployeeEntity?> fetchEmployeeByAuthUserId(
    String authUserId,
  ) async =>
      _employee;

  @override
  Future<SessionRefreshOutcome> refreshSession() async {
    refreshCalls++;
    return refreshOutcome;
  }

  @override
  Future<void> signOut() async {
    hasSession = false;
  }
}

void main() {
  late _MemoryAuthLocal local;
  late _FakeAuthRemote remote;
  late DateTime now;
  late AuthRepositoryImpl repo;

  setUp(() {
    local = _MemoryAuthLocal();
    remote = _FakeAuthRemote();
    now = DateTime.utc(2026, 12, 30, 10, 0);
    repo = AuthRepositoryImpl(
      local: local,
      remote: remote,
      pinHasher: const PinHasher(iterations: 100),
      clock: () => now,
    );
  });

  test('PIN unlock refreshes Supabase token when online', () async {
    await repo.signInWithUsername(
      const UsernameSignInParams(username: 'ahmed', password: 'secret'),
    );
    await repo.setPin(
      const SetPinParams(
        orgId: 'org-1',
        employeeId: 'emp-1',
        branchId: 'br-1',
        deviceId: 'dev-1',
        pin: '1234',
      ),
    );
    remote.refreshOutcome = SessionRefreshOutcome.refreshed;

    final result = await repo.unlockWithPin(
      const PinUnlockParams(username: 'AHMED', pin: '1234'),
    );
    expect(result, isA<Success<AuthSessionEntity>>());
    final session = (result as Success<AuthSessionEntity>).data;
    expect(remote.refreshCalls, 1);
    expect(session.needsCloudReauth, isFalse);
    expect(session.unlockedOffline, isFalse);
  });

  test('PIN unlock stays open offline and flags reauth when token expired',
      () async {
    await repo.signInWithEmail(
      const EmailSignInParams(email: 'ahmed@example.com', password: 'secret'),
    );
    await repo.setPin(
      const SetPinParams(
        orgId: 'org-1',
        employeeId: 'emp-1',
        branchId: 'br-1',
        deviceId: 'dev-1',
        pin: '1234',
      ),
    );

    remote.refreshOutcome = SessionRefreshOutcome.offline;
    final offlineResult = await repo.unlockWithPin(
      const PinUnlockParams(username: 'ahmed', pin: '1234'),
    );
    final offlineSession = (offlineResult as Success<AuthSessionEntity>).data;
    expect(offlineSession.unlockedOffline, isTrue);
    expect(offlineSession.needsCloudReauth, isFalse);

    remote.refreshOutcome = SessionRefreshOutcome.reauthRequired;
    final expiredResult = await repo.unlockWithPin(
      const PinUnlockParams(username: 'ahmed', pin: '1234'),
    );
    final expiredSession = (expiredResult as Success<AuthSessionEntity>).data;
    expect(expiredSession.unlockedOffline, isTrue);
    expect(expiredSession.needsCloudReauth, isTrue);
  });

  test('locks PIN for 30s after 5 failed attempts', () async {
    await repo.signInWithEmail(
      const EmailSignInParams(email: 'ahmed@example.com', password: 'secret'),
    );
    await repo.setPin(
      const SetPinParams(
        orgId: 'org-1',
        employeeId: 'emp-1',
        branchId: 'br-1',
        deviceId: 'dev-1',
        pin: '1234',
      ),
    );

    for (var i = 0; i < 4; i++) {
      final res = await repo.unlockWithPin(
        const PinUnlockParams(username: 'ahmed', pin: '9999'),
      );
      expect((res as Failure).error, isA<InvalidCredentialsError>());
    }
    final fifth = await repo.unlockWithPin(
      const PinUnlockParams(username: 'ahmed', pin: '9999'),
    );
    expect((fifth as Failure).error, isA<PinLockedError>());

    final duringCooldown = await repo.unlockWithPin(
      const PinUnlockParams(username: 'ahmed', pin: '1234'),
    );
    expect((duringCooldown as Failure).error, isA<PinLockedError>());

    now = now.add(const Duration(seconds: 31));
    final afterCooldown = await repo.unlockWithPin(
      const PinUnlockParams(username: 'ahmed', pin: '1234'),
    );
    expect(afterCooldown, isA<Success<AuthSessionEntity>>());
  });
}

