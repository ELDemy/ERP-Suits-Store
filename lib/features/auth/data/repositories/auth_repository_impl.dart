import 'dart:async';
import 'dart:io';

import '../../../../core/errors/errors.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/params/auth_params.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/services/secret_hasher.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._local,
    this._remote,
    SecretHasher? secretHasher,
    DateTime Function()? clock,
  })  : _secretHasher = secretHasher ?? const SecretHasher(),
        _clock = clock ?? DateTime.now;

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  final AuthLocalDataSource _local;
  final AuthRemoteDataSource? _remote;
  final SecretHasher _secretHasher;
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
            final email = await _local.getCachedEmailForEmployee(cached.id);
            final needsReauth = _remote != null && !_remote.hasSession;
            return AuthSessionEntity(
              employee: cached,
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

        await _local.cacheEmployee(employee, email: remote.currentUserEmail);
        await _local.setActiveEmployeeId(employee.id);
        return AuthSessionEntity(
          employee: employee,
          deviceId: deviceId,
          email: remote.currentUserEmail,
        );
      });

  @override
  Future<Result<AuthSessionEntity>> signInWithEmail(EmailSignInParams params) =>
      safeCall(() async {
        final email = params.email.trim();
        final password = params.password;
        if (email.isEmpty || password.isEmpty) {
          throw ValidationError.requiredField;
        }
        final remote = _remote;
        if (remote == null) {
          return _signInOffline(
            identifier: email.toLowerCase(),
            password: password,
            findEmployee: () => _local.findEmployeeByEmail(email),
          );
        }
        try {
          final result = await remote.signInWithEmail(
            email: email,
            password: password,
          );
          return await _persistCloudSession(result, password: password);
        } catch (error) {
          if (_isOfflineFailure(error)) {
            return _signInOffline(
              identifier: email.toLowerCase(),
              password: password,
              findEmployee: () => _local.findEmployeeByEmail(email),
            );
          }
          rethrow;
        }
      });

  @override
  Future<Result<AuthSessionEntity>> signInWithUsername(
    UsernameSignInParams params,
  ) =>
      safeCall(() async {
        final username = params.username.trim().toLowerCase();
        final password = params.password;
        if (username.isEmpty || password.isEmpty) {
          throw ValidationError.requiredField;
        }
        final remote = _remote;
        if (remote == null) {
          return _signInOffline(
            identifier: username,
            password: password,
            findEmployee: () => _local.findEmployeeByUsername(username),
          );
        }
        try {
          final result = await remote.signInWithUsername(
            username: username,
            password: password,
          );
          return await _persistCloudSession(result, password: password);
        } catch (error) {
          if (_isOfflineFailure(error)) {
            return _signInOffline(
              identifier: username,
              password: password,
              findEmployee: () => _local.findEmployeeByUsername(username),
            );
          }
          rethrow;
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

  bool _isOfflineFailure(Object error) =>
      error is NoInternetError ||
      error is RequestTimeoutError ||
      error is SocketException ||
      error is TimeoutException;

  Future<AuthSessionEntity> _persistCloudSession(
    RemoteAuthResult result, {
    required String password,
  }) async {
    final deviceId = await _local.getOrCreateDeviceId();
    await _local.cacheEmployee(result.employee, email: result.email);
    await _local.setActiveEmployeeId(result.employee.id);

    // Save/refresh one-way salted verifier hash so this employee can sign in
    // offline later on this device without storing plaintext/decryptable data.
    final nowIso = _clock().toUtc().toIso8601String();
    final saltHex = _secretHasher.generateSaltHex();
    final secretHash = _secretHasher.hashSecret(
      secret: password,
      orgId: result.employee.orgId,
      employeeId: result.employee.id,
      saltHex: saltHex,
    );
    await _local.saveVerifier(
      StoredVerifierRecord(
        employeeId: result.employee.id,
        deviceId: deviceId,
        secretHash: secretHash,
        saltHex: saltHex,
        updatedAtIso: nowIso,
      ),
    );

    await _local.clearLockout(result.email);
    if (result.employee.username != null) {
      await _local.clearLockout(result.employee.username!);
    }

    return AuthSessionEntity(
      employee: result.employee,
      deviceId: deviceId,
      email: result.email,
      needsCloudReauth: false,
      unlockedOffline: false,
    );
  }

  Future<AuthSessionEntity> _signInOffline({
    required String identifier,
    required String password,
    required Future<ActiveEmployeeEntity?> Function() findEmployee,
  }) async {
    final now = _clock().toUtc();
    final cooldownUntil = await _local.getCooldownUntil(identifier);
    if (cooldownUntil != null && cooldownUntil.isAfter(now)) {
      final remaining = cooldownUntil.difference(now).inSeconds;
      throw AuthLockedError(retryAfterSeconds: remaining < 1 ? 1 : remaining);
    }

    final employee = await findEmployee();
    if (employee == null) {
      throw const OfflineLoginNotAvailableError();
    }

    final deviceId = await _local.getOrCreateDeviceId();
    final verifier = await _local.getVerifier(
      employeeId: employee.id,
      deviceId: deviceId,
    );
    if (verifier == null) {
      throw const OfflineLoginNotAvailableError();
    }

    final matches = _secretHasher.verifySecret(
      secret: password,
      orgId: employee.orgId,
      employeeId: employee.id,
      saltHex: verifier.saltHex,
      storedHash: verifier.secretHash,
    );
    if (!matches) {
      final attempts = (await _local.getFailedAttempts(identifier)) + 1;
      if (attempts >= maxFailedAttempts) {
        await _local.recordFailedAttempt(
          identifier: identifier,
          count: 0,
          cooldownUntil: now.add(lockoutDuration),
        );
        throw AuthLockedError(retryAfterSeconds: lockoutDuration.inSeconds);
      }
      await _local.recordFailedAttempt(
        identifier: identifier,
        count: attempts,
      );
      throw const InvalidCredentialsError();
    }

    await _local.clearLockout(identifier);
    if (employee.username != null) {
      await _local.clearLockout(employee.username!);
    }
    await _local.cacheEmployee(employee);
    await _local.setActiveEmployeeId(employee.id);
    final email = await _local.getCachedEmailForEmployee(employee.id);

    return AuthSessionEntity(
      employee: employee,
      deviceId: deviceId,
      email: email,
      needsCloudReauth: true,
      unlockedOffline: true,
    );
  }
}
