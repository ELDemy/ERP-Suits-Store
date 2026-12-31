import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/erp_enums.dart';
import '../errors/app_error.dart';
import 'sync_constants.dart';
import 'sync_models.dart';
import 'sync_remote_datasource.dart';

/// [SyncRemoteDataSource] backed by `supabase.rpc(...)`.
class SupabaseSyncRemoteDataSourceImpl implements SyncRemoteDataSource {
  const SupabaseSyncRemoteDataSourceImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<RegisteredDevice> registerDevice({
    required String deviceId,
    required String name,
    required DevicePlatform platform,
  }) async {
    final raw = await _runRpc(
      SyncRpcNames.registerDevice,
      params: {
        SyncRpcParams.deviceId: deviceId,
        SyncRpcParams.name: name,
        SyncRpcParams.platform: platform.dbValue,
      },
    );
    final map = _asMap(raw);
    return RegisteredDevice(
      id: _requireString(map, SyncPayloadKeys.id),
      orgId: _requireString(map, SyncPayloadKeys.orgId),
      deviceNum: _requireInt(map, SyncPayloadKeys.deviceNum),
      name: _requireString(map, SyncPayloadKeys.name),
      platform: DevicePlatform.fromDb(
        _requireString(map, SyncPayloadKeys.platform),
      ),
      isRevoked: map[SyncPayloadKeys.isRevoked] == true,
      registeredAt: _requireString(map, SyncPayloadKeys.registeredAt),
    );
  }

  @override
  Future<SyncPushResult> executeOperation({
    required String operationId,
    required String rpcName,
    required Map<String, Object?> payload,
  }) async {
    final raw = await _runRpc(
      rpcName,
      params: {
        SyncRpcParams.operationId: operationId,
        SyncRpcParams.payload: payload,
      },
    );
    final map = _asMap(raw);
    return SyncPushResult(
      applied: map[SyncPayloadKeys.applied] != false,
      syncSeq: _requireInt(map, SyncPayloadKeys.syncSeq),
    );
  }

  @override
  Future<PullChangesBatch> pullChanges({
    required int lastPulledSeq,
    String? branchId,
  }) async {
    final raw = await _runRpc(
      SyncRpcNames.pullChanges,
      params: {
        SyncRpcParams.lastPulledSeq: lastPulledSeq,
        SyncRpcParams.branchId: branchId,
      },
    );
    final map = _asMap(raw);
    final upToSeq = _requireInt(map, SyncPayloadKeys.upToSeq);
    final rowsByTable = <String, List<Map<String, Object?>>>{};
    for (final tableName in SyncTableNames.pullOrder) {
      final rawList = map[tableName];
      if (rawList is! List) {
        rowsByTable[tableName] = const [];
        continue;
      }
      rowsByTable[tableName] = rawList
          .map((item) => _asMap(item))
          .toList(growable: false);
    }
    return PullChangesBatch(upToSeq: upToSeq, rowsByTable: rowsByTable);
  }

  Future<Object?> _runRpc(
    String rpcName, {
    required Map<String, Object?> params,
  }) async {
    try {
      return await _client.rpc<Object?>(rpcName, params: params);
    } on PostgrestException catch (error) {
      throw _mapPostgrestError(error);
    } on AuthException catch (error) {
      throw HttpStatusError(statusCode: 401, serverMessage: error.message);
    }
  }

  AppError _mapPostgrestError(PostgrestException error) {
    final message = error.message;
    if (message.contains('unauthorized')) {
      return HttpStatusError(statusCode: 401, serverMessage: message);
    }
    if (message.contains('forbidden')) {
      return HttpStatusError(statusCode: 403, serverMessage: message);
    }
    final status = switch (error.code) {
      '401' => 401,
      'PGRST301' || '42501' || '403' => 403,
      '23505' => 409,
      '22P02' || '23503' || '23514' => 422,
      _ => 400,
    };
    return HttpStatusError(statusCode: status, serverMessage: message);
  }

  Map<String, Object?> _asMap(Object? raw) {
    if (raw is Map) {
      return raw.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const SerializationError();
  }

  String _requireString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is String && value.isNotEmpty) return value;
    throw const SerializationError();
  }

  int _requireInt(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw const SerializationError();
  }
}
