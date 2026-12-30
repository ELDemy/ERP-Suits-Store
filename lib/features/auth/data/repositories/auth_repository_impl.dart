import '../../../../core/errors/errors.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/params/auth_params.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/services/pin_hasher.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._local,
    this._remote,
    this._outboxWriter,
    PinHasher? pinHasher,
    DateTime Function()? clock,
  })  : _pinHasher = pinHasher ?? const PinHasher(),
        _clock = clock ?? DateTime.now;

  static const int maxFailedPinAttempts = 5;
  static const Duration pinLockoutDuration = Duration(seconds: 30);

  final AuthLocalDataSource _local;
  final AuthRemoteDataSource? _remote;
  final OutboxWriter? _outboxWriter;
  final PinHasher _pinHasher;
  final DateTime Function() _clock;

  @override
  bool get isRemoteConfigured => _remote != null;

  @override
  Future<Result<AuthSessionEntity?>> restoreSession() => safeCall(() async {
        final deviceId = await _local.getOrCreateDeviceId();
        final activeEmployeeId = await _local.getActiveEmployeeId();
        if (activeEmployeeId != null) {
          final cached = await _local.getCachedEmployeeById(activeEmployeeId);
          if (cached != null) {
            final pin = await _local.getPin(
              employeeId: cached.id,
              deviceId: deviceId,
            );
            final email = await _local.getCachedEmailForEmployee(cached.id);
            final needsReauth = _remote != null && !_remote.hasSession;
            return AuthSessionEntity(
              employee: cached.copyWith(hasLocalPin: pin != null),
              deviceId: deviceId,
              email: email ?? _remote?.currentUserEmail,
              needsCloudReauth: needsReauth,
            );
          }
        }

        final remote = _remote;
        if (remote == null || !remote.hasSession) return null;
        final authUserId = remote.currentUserId;
        if (authUserId == null) return null;

        var employee = await _local.findEmployeeByAuthUserId(authUserId);
        if (employee == null) {
          try {
            employee = await remote.fetchEmployeeByAuthUserId(authUserId);
          } catch (_) {
            // Stay safely signed out if we cannot resolve employee offline.
            return null;
          }
        }
        if (employee == null) return null;

        final pin = await _local.getPin(
          employeeId: employee.id,
          deviceId: deviceId,
        );
        await _local.cacheEmployee(employee, email: remote.currentUserEmail);
        await _local.setActiveEmployeeId(employee.id);
        return AuthSessionEntity(
          employee: employee.copyWith(hasLocalPin: pin != null),
          deviceId: deviceId,
          email: remote.currentUserEmail,
        );
      });

  @override
  Future<Result<AuthSessionEntity>> signInWithEmail(EmailSignInParams params) =>
      safeCall(() async {
        final remote = _remote;
        if (remote == null) {
          throw const SyncNotConfiguredError();
        }
        final email = params.email.trim();
        final password = params.password;
        if (email.isEmpty || password.isEmpty) {
          throw ValidationError.requiredField;
        }
        final result = await remote.signInWithEmail(
          email: email,
          password: password,
        );
        return _persistCloudSession(result);
      });

  @override
  Future<Result<AuthSessionEntity>> signInWithUsername(
    UsernameSignInParams params,
  ) =>
      safeCall(() async {
        final remote = _remote;
        if (remote == null) {
          throw const SyncNotConfiguredError();
        }
        final username = params.username.trim().toLowerCase();
        final password = params.password;
        if (username.isEmpty || password.isEmpty) {
          throw ValidationError.requiredField;
        }
        final result = await remote.signInWithUsername(
          username: username,
          password: password,
        );
        return _persistCloudSession(result);
      });

  @override
  Future<Result<AuthSessionEntity>> unlockWithPin(PinUnlockParams params) =>
      safeCall(() async {
        final username = params.username.trim().toLowerCase();
        final pin = params.pin.trim();
        if (username.isEmpty || pin.isEmpty) {
          throw ValidationError.requiredField;
        }
        if (!PinHasher.isValidPin(pin)) {
          throw ValidationError.invalidInput;
        }

        final now = _clock().toUtc();
        final cooldownUntil = await _local.getPinCooldownUntil(username);
        if (cooldownUntil != null && cooldownUntil.isAfter(now)) {
          final remaining = cooldownUntil.difference(now).inSeconds;
          throw PinLockedError(retryAfterSeconds: remaining < 1 ? 1 : remaining);
        }

        final employee = await _local.findEmployeeByUsername(username);
        if (employee == null) {
          throw const InvalidCredentialsError();
        }

        final deviceId = await _local.getOrCreateDeviceId();
        final storedPin = await _local.getPin(
          employeeId: employee.id,
          deviceId: deviceId,
        );
        if (storedPin == null) {
          throw const PinNotConfiguredError();
        }

        final matches = _pinHasher.verifyPin(
          pin: pin,
          orgId: employee.orgId,
          employeeId: employee.id,
          saltHex: storedPin.saltHex,
          storedHash: storedPin.pinHash,
        );
        if (!matches) {
          final attempts = (await _local.getFailedPinAttempts(username)) + 1;
          if (attempts >= maxFailedPinAttempts) {
            await _local.recordFailedPinAttempt(
              username: username,
              count: 0,
              cooldownUntil: now.add(pinLockoutDuration),
            );
            throw PinLockedError(
              retryAfterSeconds: pinLockoutDuration.inSeconds,
            );
          }
          await _local.recordFailedPinAttempt(
            username: username,
            count: attempts,
          );
          throw const InvalidCredentialsError();
        }

        await _local.clearPinLockout(username);
        await _local.cacheEmployee(employee);
        await _local.setActiveEmployeeId(employee.id);

        final email = await _local.getCachedEmailForEmployee(employee.id);
        final remote = _remote;
        var needsCloudReauth = false;
        var unlockedOffline = true;

        if (remote != null) {
          final refresh = await remote.refreshSession();
          switch (refresh) {
            case SessionRefreshOutcome.refreshed:
              needsCloudReauth = false;
              unlockedOffline = false;
            case SessionRefreshOutcome.offline:
              needsCloudReauth = false;
              unlockedOffline = true;
            case SessionRefreshOutcome.reauthRequired:
            case SessionRefreshOutcome.noSession:
              needsCloudReauth = true;
              unlockedOffline = true;
          }
        }

        return AuthSessionEntity(
          employee: employee.copyWith(hasLocalPin: true),
          deviceId: deviceId,
          email: email ?? remote?.currentUserEmail,
          needsCloudReauth: needsCloudReauth,
          unlockedOffline: unlockedOffline,
        );
      });

  @override
  Future<Result<void>> setPin(SetPinParams params) => safeCall(() async {
        final pin = params.pin.trim();
        if (!PinHasher.isValidPin(pin)) {
          throw ValidationError.invalidInput;
        }
        final nowIso = _clock().toUtc().toIso8601String();
        final saltHex = _pinHasher.generateSaltHex();
        final pinHash = _pinHasher.hashPin(
          pin: pin,
          orgId: params.orgId,
          employeeId: params.employeeId,
          saltHex: saltHex,
        );
        await _local.savePin(
          StoredPinRecord(
            employeeId: params.employeeId,
            deviceId: params.deviceId,
            pinHash: pinHash,
            saltHex: saltHex,
            updatedAtIso: nowIso,
          ),
          orgId: params.orgId,
        );

        final outboxWriter = _outboxWriter;
        if (outboxWriter != null) {
          await outboxWriter.enqueue(
            actor: ActingContext(
              orgId: params.orgId,
              branchId: params.branchId,
              employeeId: params.employeeId,
              deviceId: params.deviceId,
            ),
            rpcName: SyncRpcNames.setEmployeePin,
            payload: {
              SyncPayloadKeys.employeeId: params.employeeId,
              SyncPayloadKeys.pinHash: pinHash,
              SyncPayloadKeys.pinSalt: saltHex,
              SyncPayloadKeys.editedAt: nowIso,
              SyncPayloadKeys.deviceId: params.deviceId,
            },
            writes: [SyncEntity.employee.key(params.employeeId)],
          );
        }
      });

  @override
  Future<Result<void>> signOut() => safeCall(() async {
        await _local.setActiveEmployeeId(null);
        final remote = _remote;
        if (remote != null && remote.hasSession) {
          try {
            await remote.signOut();
          } catch (_) {
            // Local sign-out must succeed even when offline.
          }
        }
      });

  Future<AuthSessionEntity> _persistCloudSession(
    RemoteAuthResult result,
  ) async {
    final deviceId = await _local.getOrCreateDeviceId();
    final pin = await _local.getPin(
      employeeId: result.employee.id,
      deviceId: deviceId,
    );
    await _local.cacheEmployee(result.employee, email: result.email);
    await _local.setActiveEmployeeId(result.employee.id);
    if (result.employee.username != null) {
      await _local.clearPinLockout(result.employee.username!);
    }
    return AuthSessionEntity(
      employee: result.employee.copyWith(hasLocalPin: pin != null),
      deviceId: deviceId,
      email: result.email,
      needsCloudReauth: false,
      unlockedOffline: false,
    );
  }
}
