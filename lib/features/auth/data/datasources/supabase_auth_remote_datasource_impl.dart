import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_error.dart';
import '../../domain/entities/auth_entities.dart';
import 'auth_remote_datasource.dart';

final class SupabaseAuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const SupabaseAuthRemoteDataSourceImpl(this._client);

  static const _usernameLoginFunction = 'username-login';
  final SupabaseClient _client;

  @override
  bool get hasSession => _client.auth.currentSession != null;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  String? get currentUserEmail => _client.auth.currentUser?.email;

  @override
  Future<RemoteAuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const InvalidCredentialsError();
      }
      final employee = await fetchEmployeeByAuthUserId(user.id);
      if (employee == null) {
        await _client.auth.signOut();
        throw const EmployeeNotLinkedError();
      }
      return RemoteAuthResult(
        employee: employee,
        email: user.email ?? email,
      );
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } on PostgrestException catch (error) {
      throw _mapPostgrestException(error);
    }
  }

  @override
  Future<RemoteAuthResult> signInWithUsername({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _client.functions.invoke(
        _usernameLoginFunction,
        body: {
          'username': username,
          'password': password,
        },
      );
      if (response.status == 401) {
        assert(() {
          // ignore: avoid_print
          print('[SupabaseAuth] username-login 401 data=${response.data}');
          return true;
        }());
        throw const InvalidCredentialsError();
      }
      if (response.status == 404) {
        assert(() {
          // ignore: avoid_print
          print('[SupabaseAuth] username-login 404 data=${response.data}');
          return true;
        }());
        if (_isInvalidPathError(response.data)) {
          throw HttpStatusError(
            statusCode: 404,
            serverMessage: response.data?.toString(),
          );
        }
        throw const UsernameLoginUnavailableError();
      }
      if (response.status < 200 || response.status >= 300) {
        assert(() {
          // ignore: avoid_print
          print(
            '[SupabaseAuth] username-login status=${response.status} '
            'data=${response.data}',
          );
          return true;
        }());
        throw HttpStatusError(
          statusCode: response.status,
          serverMessage: response.data?.toString(),
        );
      }
      final data = response.data;
      if (data is! Map) {
        assert(() {
          // ignore: avoid_print
          print(
            '[SupabaseAuth] username-login unexpected data type='
            '${data.runtimeType} value=$data',
          );
          return true;
        }());
        throw const SerializationError();
      }
      final refreshToken = data['refresh_token'];
      final email = data['email'];
      final rawEmployee = data['employee'];
      if (refreshToken is! String ||
          refreshToken.isEmpty ||
          email is! String ||
          rawEmployee is! Map) {
        assert(() {
          // ignore: avoid_print
          print(
            '[SupabaseAuth] username-login missing fields keys=${data.keys}',
          );
          return true;
        }());
        throw const SerializationError();
      }
      await _client.auth.setSession(refreshToken);
      final employee = _mapEmployee(
        rawEmployee.map((k, v) => MapEntry(k.toString(), v)),
      );
      return RemoteAuthResult(employee: employee, email: email);
    } on FunctionException catch (error) {
      assert(() {
        // ignore: avoid_print
        print(
          '[SupabaseAuth] username-login FunctionException '
          'status=${error.status} reason=${error.reasonPhrase} '
          'details=${error.details}',
        );
        return true;
      }());
      if (error.status == 401) {
        throw const InvalidCredentialsError();
      }
      if (error.status == 404) {
        final rawDetails = error.details ?? error.reasonPhrase;
        if (_isInvalidPathError(rawDetails)) {
          throw HttpStatusError(
            statusCode: 404,
            serverMessage: rawDetails?.toString(),
          );
        }
        throw const UsernameLoginUnavailableError();
      }
      throw HttpStatusError(
        statusCode: error.status,
        serverMessage: error.details?.toString() ?? error.reasonPhrase,
      );
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } on PostgrestException catch (error) {
      throw _mapPostgrestException(error);
    }
  }

  @override
  Future<ActiveEmployeeEntity?> fetchEmployeeByAuthUserId(
    String authUserId,
  ) async {
    final row = await _client
        .from('employees')
        .select(
          'id, org_id, branch_id, role_id, name, username, phone, auth_user_id',
        )
        .eq('auth_user_id', authUserId)
        .eq('is_active', true)
        .isFilter('archived_at', null)
        .maybeSingle();
    if (row == null) return null;
    return _mapEmployee(row);
  }

  @override
  Future<SessionRefreshOutcome> refreshSession() async {
    if (_client.auth.currentSession == null) {
      return SessionRefreshOutcome.noSession;
    }
    try {
      final response = await _client.auth.refreshSession();
      return response.session != null
          ? SessionRefreshOutcome.refreshed
          : SessionRefreshOutcome.reauthRequired;
    } on AuthException catch (error) {
      final status = error.statusCode;
      if (status == '400' || status == '401' || status == '403') {
        return SessionRefreshOutcome.reauthRequired;
      }
      final msg = error.message.toLowerCase();
      if (msg.contains('socket') ||
          msg.contains('network') ||
          msg.contains('failed host lookup') ||
          msg.contains('connection')) {
        return SessionRefreshOutcome.offline;
      }
      return SessionRefreshOutcome.reauthRequired;
    } on SocketException {
      return SessionRefreshOutcome.offline;
    } on TimeoutException {
      return SessionRefreshOutcome.offline;
    } catch (_) {
      return SessionRefreshOutcome.offline;
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  ActiveEmployeeEntity _mapEmployee(Map<String, dynamic> row) =>
      ActiveEmployeeEntity(
        id: row['id'] as String,
        orgId: row['org_id'] as String,
        branchId: row['branch_id'] as String,
        roleId: row['role_id'] as String,
        name: row['name'] as String,
        username: row['username'] as String?,
        phone: row['phone'] as String?,
        authUserId: row['auth_user_id'] as String?,
      );

  bool _isInvalidPathError(Object? details) {
    final text = details?.toString() ?? '';
    return text.contains('PGRST125') ||
        text.toLowerCase().contains('invalid path');
  }

  AppError _mapPostgrestException(PostgrestException error) {
    assert(() {
      // ignore: avoid_print
      print(
        '[SupabaseAuth] PostgrestException code=${error.code} '
        'message=${error.message} details=${error.details} hint=${error.hint}',
      );
      return true;
    }());
    final status = switch (error.code) {
      '401' => 401,
      'PGRST301' || '42501' || '403' => 403,
      _ => 400,
    };
    return HttpStatusError(statusCode: status, serverMessage: error.message);
  }

  AppError _mapAuthException(AuthException error) {
    assert(() {
      // ignore: avoid_print
      print(
        '[SupabaseAuth] AuthException status=${error.statusCode} '
        'message=${error.message}',
      );
      return true;
    }());
    final msg = error.message.toLowerCase();
    if (error.statusCode == '400' ||
        error.statusCode == '401' ||
        msg.contains('invalid login credentials') ||
        msg.contains('invalid_credentials')) {
      return const InvalidCredentialsError();
    }
    final parsedStatus = int.tryParse(error.statusCode ?? '');
    if (parsedStatus != null) {
      return HttpStatusError(
        statusCode: parsedStatus,
        serverMessage: error.message,
      );
    }
    return const NoInternetError();
  }
}

