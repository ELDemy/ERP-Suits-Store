import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/auth_entities.dart';
import '../daos/local_auth_pin_dao.dart';
import 'auth_local_datasource.dart';

final class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({
    required this._dao,
    this._prefs,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  static const _deviceIdKey = 'auth.device_id';
  static const _activeEmployeeIdKey = 'auth.active_employee_id';
  static const _cachedEmployeesKey = 'auth.cached_employees_v1';
  static const _cachedEmailsKey = 'auth.cached_emails_v1';
  static const _pinAttemptsPrefix = 'auth.pin_attempts.';
  static const _pinCooldownPrefix = 'auth.pin_cooldown.';

  final LocalAuthPinDao _dao;
  final SharedPreferences? _prefs;
  final Uuid _uuid;
  final Map<String, String> _memory = {};

  String? _readString(String key) =>
      _prefs != null ? _prefs.getString(key) : _memory[key];

  Future<void> _writeString(String key, String value) async {
    if (_prefs != null) {
      await _prefs.setString(key, value);
    } else {
      _memory[key] = value;
    }
  }

  Future<void> _removeKey(String key) async {
    if (_prefs != null) {
      await _prefs.remove(key);
    } else {
      _memory.remove(key);
    }
  }

  @override
  Future<String> getOrCreateDeviceId() async {
    final existing = _readString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final generated = _uuid.v4();
    await _writeString(_deviceIdKey, generated);
    return generated;
  }

  @override
  Future<void> cacheEmployee(
    ActiveEmployeeEntity employee, {
    String? email,
  }) async {
    final map = _readJsonMap(_cachedEmployeesKey);
    map[employee.id] = {
      'id': employee.id,
      'org_id': employee.orgId,
      'branch_id': employee.branchId,
      'role_id': employee.roleId,
      'name': employee.name,
      'username': employee.username,
      'phone': employee.phone,
      'auth_user_id': employee.authUserId,
    };
    await _writeString(_cachedEmployeesKey, jsonEncode(map));

    if (email != null && email.trim().isNotEmpty) {
      final emails = _readJsonMap(_cachedEmailsKey);
      emails[employee.id] = email.trim();
      await _writeString(_cachedEmailsKey, jsonEncode(emails));
    }
  }

  @override
  Future<ActiveEmployeeEntity?> getCachedEmployeeById(String employeeId) async {
    final map = _readJsonMap(_cachedEmployeesKey);
    final raw = map[employeeId];
    if (raw is! Map) return null;
    return _employeeFromMap(raw);
  }

  @override
  Future<ActiveEmployeeEntity?> findEmployeeByUsername(String username) async {
    final normalized = username.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    final row = await _dao.findEmployeeByUsername(normalized);
    if (row != null) {
      return ActiveEmployeeEntity(
        id: row.id,
        orgId: row.orgId,
        branchId: row.branchId,
        roleId: row.roleId,
        name: row.name,
        username: row.username,
        phone: row.phone,
        authUserId: row.authUserId,
      );
    }

    final map = _readJsonMap(_cachedEmployeesKey);
    for (final value in map.values) {
      if (value is! Map) continue;
      final cachedUsername = (value['username'] as String?)?.trim().toLowerCase();
      if (cachedUsername == normalized) {
        return _employeeFromMap(value);
      }
    }
    return null;
  }

  @override
  Future<ActiveEmployeeEntity?> findEmployeeByAuthUserId(
    String authUserId,
  ) async {
    final row = await _dao.findEmployeeByAuthUserId(authUserId);
    if (row != null) {
      return ActiveEmployeeEntity(
        id: row.id,
        orgId: row.orgId,
        branchId: row.branchId,
        roleId: row.roleId,
        name: row.name,
        username: row.username,
        phone: row.phone,
        authUserId: row.authUserId,
      );
    }

    final map = _readJsonMap(_cachedEmployeesKey);
    for (final value in map.values) {
      if (value is! Map) continue;
      if (value['auth_user_id'] == authUserId) {
        return _employeeFromMap(value);
      }
    }
    return null;
  }

  @override
  Future<String?> getActiveEmployeeId() async =>
      _readString(_activeEmployeeIdKey);

  @override
  Future<void> setActiveEmployeeId(String? employeeId) async {
    if (employeeId == null || employeeId.isEmpty) {
      await _removeKey(_activeEmployeeIdKey);
    } else {
      await _writeString(_activeEmployeeIdKey, employeeId);
    }
  }

  @override
  Future<String?> getCachedEmailForEmployee(String employeeId) async {
    final emails = _readJsonMap(_cachedEmailsKey);
    final value = emails[employeeId];
    return value is String && value.isNotEmpty ? value : null;
  }

  @override
  Future<StoredPinRecord?> getPin({
    required String employeeId,
    required String deviceId,
  }) async {
    // Prefer synced server-pulled PIN hash on `employees` so cross-device
    // updates/resets win immediately over an older local entry.
    final empRow = await _dao.findEmployeeRowById(employeeId);
    if (empRow != null &&
        empRow.pinHash != null &&
        empRow.pinHash!.isNotEmpty &&
        empRow.pinSalt != null &&
        empRow.pinSalt!.isNotEmpty) {
      return StoredPinRecord(
        employeeId: empRow.id,
        deviceId: deviceId,
        pinHash: empRow.pinHash!,
        saltHex: empRow.pinSalt!,
        updatedAtIso: empRow.editedAt,
      );
    }

    final row = await _dao.findPin(employeeId: employeeId, deviceId: deviceId);
    if (row == null) return null;
    return StoredPinRecord(
      employeeId: row.employeeId,
      deviceId: row.deviceId,
      pinHash: row.pinHash,
      saltHex: row.salt,
      updatedAtIso: row.updatedAt,
    );
  }

  @override
  Future<void> savePin(
    StoredPinRecord record, {
    required String orgId,
  }) async {
    await _dao.upsertPin(
      LocalAuthPinsCompanion(
        employeeId: Value(record.employeeId),
        deviceId: Value(record.deviceId),
        pinHash: Value(record.pinHash),
        salt: Value(record.saltHex),
        updatedAt: Value(record.updatedAtIso),
      ),
    );
    await _dao.updateEmployeePinIfPresent(
      orgId: orgId,
      employeeId: record.employeeId,
      pinHash: record.pinHash,
      pinSalt: record.saltHex,
      editedAtIso: record.updatedAtIso,
    );
  }

  @override
  Future<int> getFailedPinAttempts(String username) async {
    final key = '$_pinAttemptsPrefix${username.trim().toLowerCase()}';
    final raw = _readString(key);
    return raw == null ? 0 : (int.tryParse(raw) ?? 0);
  }

  @override
  Future<DateTime?> getPinCooldownUntil(String username) async {
    final key = '$_pinCooldownPrefix${username.trim().toLowerCase()}';
    final raw = _readString(key);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> recordFailedPinAttempt({
    required String username,
    required int count,
    DateTime? cooldownUntil,
  }) async {
    final normalized = username.trim().toLowerCase();
    await _writeString('$_pinAttemptsPrefix$normalized', '$count');
    if (cooldownUntil != null) {
      await _writeString(
        '$_pinCooldownPrefix$normalized',
        cooldownUntil.toUtc().toIso8601String(),
      );
    }
  }

  @override
  Future<void> clearPinLockout(String username) async {
    final normalized = username.trim().toLowerCase();
    await _removeKey('$_pinAttemptsPrefix$normalized');
    await _removeKey('$_pinCooldownPrefix$normalized');
  }

  Map<String, Object?> _readJsonMap(String key) {
    final raw = _readString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {
      // Ignore corrupt cache safely.
    }
    return {};
  }

  ActiveEmployeeEntity _employeeFromMap(Map raw) => ActiveEmployeeEntity(
        id: raw['id'] as String,
        orgId: raw['org_id'] as String,
        branchId: raw['branch_id'] as String,
        roleId: raw['role_id'] as String,
        name: raw['name'] as String,
        username: raw['username'] as String?,
        phone: raw['phone'] as String?,
        authUserId: raw['auth_user_id'] as String?,
      );
}
