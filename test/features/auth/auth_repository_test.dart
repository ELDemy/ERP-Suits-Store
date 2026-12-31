import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/errors/app_error.dart';
import 'package:suits_store/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:suits_store/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:suits_store/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:suits_store/features/auth/domain/entities/auth_entities.dart';
import 'package:suits_store/features/auth/domain/params/auth_params.dart';
import 'package:suits_store/features/auth/domain/services/secret_hasher.dart';

const _employee = ActiveEmployeeEntity(
  id: 'emp-1',
  orgId: 'org-1',
  branchId: 'br-1',
  roleId: 'role-owner',
  name: 'Demo Owner',
  username: 'owner',
  authUserId: 'auth-1',
);

final class _FakeLocalAuthDataSource implements AuthLocalDataSource {
  String deviceId = 'dev-1';
  String? activeEmployeeId;
  final Map<String, ActiveEmployeeEntity> employees = {};
  final Map<String, String> emails = {};
  final Map<String, StoredVerifierRecord> verifiers = {};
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
    if (email != null) {
      emails[employee.id] = email;
    }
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
  Future<ActiveEmployeeEntity?> findEmployeeByEmail(String email) async {
    final norm = email.trim().toLowerCase();
    for (final entry in emails.entries) {
      if (entry.value.trim().toLowerCase() == norm) {
        return employees[entry.key];
      }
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
  Future<StoredVerifierRecord?> getVerifier({
    required String employeeId,
    required String deviceId,
  }) async =>
      verifiers['$employeeId|$deviceId'];

  @override
  Future<void> saveVerifier(StoredVerifierRecord record) async {
    verifiers['${record.employeeId}|${record.deviceId}'] = record;
  }

  @override
  Future<int> getFailedAttempts(String identifier) async =>
      attempts[identifier.toLowerCase()] ?? 0;

  @override
  Future<DateTime?> getCooldownUntil(String identifier) async =>
      cooldowns[identifier.toLowerCase()];

  @override
  Future<void> recordFailedAttempt({
    required String identifier,
    required int count,
    DateTime? cooldownUntil,
  }) async {
    final key = identifier.toLowerCase();
    attempts[key] = count;
    if (cooldownUntil != null) {
      cooldowns[key] = cooldownUntil;
    }
  }

  @override
  Future<void> clearLockout(String identifier) async {
    final key = identifier.toLowerCase();
    attempts.remove(key);
    cooldowns.remove(key);
  }
}

final class _FakeRemoteAuthDataSource implements AuthRemoteDataSource {
  Object? nextError;
  bool signedIn = false;

  @override
  bool get hasSession => signedIn;

  @override
  String? get currentUserId => signedIn ? _employee.authUserId : null;

  @override
  String? get currentUserEmail => signedIn ? 'owner@example.test' : null;

  @override
  Future<ActiveEmployeeEntity?> fetchEmployeeByAuthUserId(
    String authUserId,
  ) async =>
      _employee;

  @override
  Future<SessionRefreshOutcome> refreshSession() async =>
      signedIn ? SessionRefreshOutcome.refreshed : SessionRefreshOutcome.noSession;

  @override
  Future<RemoteAuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (nextError != null) throw nextError!;
    signedIn = true;
    return RemoteAuthResult(employee: _employee, email: email);
  }

  @override
  Future<RemoteAuthResult> signInWithUsername({
    required String username,
    required String password,
  }) async {
    if (nextError != null) throw nextError!;
    signedIn = true;
    return const RemoteAuthResult(
      employee: _employee,
      email: 'owner@example.test',
    );
  }

  @override
  Future<void> signOut() async {
    signedIn = false;
  }
}

void main() {
  const hasher = SecretHasher(iterations: 100);
  var now = DateTime.utc(2026, 12, 31, 12, 0);

  AuthRepositoryImpl createRepo({
    required _FakeLocalAuthDataSource local,
    required _FakeRemoteAuthDataSource remote,
  }) =>
      AuthRepositoryImpl(
        local: local,
        remote: remote,
        secretHasher: hasher,
        clock: () => now,
      );

  test('online login saves one-way verifier enabling offline login later',
      () async {
    final local = _FakeLocalAuthDataSource();
    final remote = _FakeRemoteAuthDataSource();
    final repo = createRepo(local: local, remote: remote);

    final online = await repo.signInWithUsername(
      const UsernameSignInParams(
        username: 'owner',
        password: 'MyStrongPassword!1',
      ),
    );
    expect(online.isSuccess, isTrue);
    expect(online.dataOrNull!.unlockedOffline, isFalse);
    expect(online.dataOrNull!.needsCloudReauth, isFalse);

    final stored = local.verifiers['emp-1|dev-1'];
    expect(stored, isNotNull);
    expect(stored!.secretHash, isNot(contains('MyStrongPassword!1')));

    await repo.signOut();

    // Simulate offline network error: correct password unlocks offline.
    remote.nextError = const NoInternetError();
    final offlineOk = await repo.signInWithUsername(
      const UsernameSignInParams(
        username: 'owner',
        password: 'MyStrongPassword!1',
      ),
    );
    expect(offlineOk.isSuccess, isTrue);
    expect(offlineOk.dataOrNull!.unlockedOffline, isTrue);
    expect(offlineOk.dataOrNull!.needsCloudReauth, isTrue);

    // Offline email sign-in also resolves via cached email.
    final offlineEmail = await repo.signInWithEmail(
      const EmailSignInParams(
        email: 'owner@example.test',
        password: 'MyStrongPassword!1',
      ),
    );
    expect(offlineEmail.isSuccess, isTrue);
    expect(offlineEmail.dataOrNull!.unlockedOffline, isTrue);
  });

  test('online wrong password never falls back to offline verifier', () async {
    final local = _FakeLocalAuthDataSource();
    final remote = _FakeRemoteAuthDataSource();
    final repo = createRepo(local: local, remote: remote);

    await repo.signInWithUsername(
      const UsernameSignInParams(
        username: 'owner',
        password: 'MyStrongPassword!1',
      ),
    );
    await repo.signOut();

    remote.nextError = const InvalidCredentialsError();
    final wrong = await repo.signInWithUsername(
      const UsernameSignInParams(
        username: 'owner',
        password: 'MyStrongPassword!1',
      ),
    );
    expect(wrong.isFailure, isTrue);
    expect(wrong.errorOrNull, isA<InvalidCredentialsError>());
  });

  test('locks offline password attempts for 30s after 5 failures', () async {
    final local = _FakeLocalAuthDataSource();
    final remote = _FakeRemoteAuthDataSource();
    final repo = createRepo(local: local, remote: remote);

    await repo.signInWithUsername(
      const UsernameSignInParams(
        username: 'owner',
        password: 'MyStrongPassword!1',
      ),
    );
    await repo.signOut();
    remote.nextError = const NoInternetError();

    for (var i = 0; i < 4; i++) {
      final res = await repo.signInWithUsername(
        const UsernameSignInParams(username: 'owner', password: 'wrong'),
      );
      expect(res.errorOrNull, isA<InvalidCredentialsError>());
    }
    final fifth = await repo.signInWithUsername(
      const UsernameSignInParams(username: 'owner', password: 'wrong'),
    );
    expect(fifth.errorOrNull, isA<AuthLockedError>());

    final blocked = await repo.signInWithUsername(
      const UsernameSignInParams(
        username: 'owner',
        password: 'MyStrongPassword!1',
      ),
    );
    expect(blocked.errorOrNull, isA<AuthLockedError>());
  });

  test('offline login fails clearly before first online login', () async {
    final local = _FakeLocalAuthDataSource();
    final remote = _FakeRemoteAuthDataSource()
      ..nextError = const NoInternetError();
    final repo = createRepo(local: local, remote: remote);

    final res = await repo.signInWithUsername(
      const UsernameSignInParams(username: 'owner', password: 'any'),
    );
    expect(res.isFailure, isTrue);
    expect(res.errorOrNull, isA<OfflineLoginNotAvailableError>());
  });
}
