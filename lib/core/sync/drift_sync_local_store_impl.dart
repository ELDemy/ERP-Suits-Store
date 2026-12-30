import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../domain/erp_enums.dart';
import 'sync_constants.dart';
import 'sync_local_store.dart';
import 'sync_models.dart';

/// [SyncLocalStore] backed by the local Drift [AppDatabase].
///
/// Uses `INSERT ... ON CONFLICT (...) DO UPDATE SET ...` instead of
/// `INSERT OR REPLACE` so SQLite foreign-key checks (`PRAGMA foreign_keys = ON`)
/// never cascade-delete or fail on parent row updates.
class DriftSyncLocalStoreImpl implements SyncLocalStore {
  DriftSyncLocalStoreImpl(this._db)
      : _tablesByName = {
          for (final table in _db.allTables) table.actualTableName: table,
        };

  final AppDatabase _db;
  final Map<String, TableInfo<Table, Object?>> _tablesByName;

  @override
  Future<int> getLastPulledSeq(String orgId) async {
    final row = await (_db.select(_db.localSyncState)
          ..where((t) => t.orgId.equals(orgId)))
        .getSingleOrNull();
    return row?.lastPulledSeq ?? 0;
  }

  @override
  Future<SyncStatusSnapshot> getSyncSnapshot(String orgId) async {
    final state = await (_db.select(_db.localSyncState)
          ..where((t) => t.orgId.equals(orgId)))
        .getSingleOrNull();
    final outboxRows = await (_db.select(_db.localOutboxOps)
          ..where((t) => t.status.isNotValue(OutboxStatus.done.dbValue)))
        .get();
    final failedCount = outboxRows
        .where((r) => r.status == OutboxStatus.failed.dbValue)
        .length;
    final pendingFiles = await (_db.select(_db.localAttachmentFiles)
          ..where(
            (t) =>
                t.uploadStatus.equals(AttachmentUploadStatus.pending.dbValue) |
                t.uploadStatus.equals(AttachmentUploadStatus.failed.dbValue),
          ))
        .get();
    return SyncStatusSnapshot(
      isDeviceRegistered: state != null,
      deviceId: state?.deviceId,
      deviceNum: state?.deviceNum,
      lastPulledSeq: state?.lastPulledSeq ?? 0,
      lastSyncedAtIso: state?.lastSyncedAt,
      pendingOutboxCount: outboxRows.length,
      failedOutboxCount: failedCount,
      pendingAttachmentCount: pendingFiles.length,
    );
  }

  @override
  Future<void> saveRegisteredDevice(RegisteredDevice device) =>
      _db.transaction(() async {
        await _db.into(_db.devices).insertOnConflictUpdate(
              DevicesCompanion.insert(
                id: device.id,
                orgId: device.orgId,
                deviceNum: device.deviceNum,
                name: device.name,
                platform: device.platform.dbValue,
                isRevoked: Value(device.isRevoked),
                registeredAt: device.registeredAt,
              ),
            );
        await _db.customStatement(
          'INSERT INTO local_sync_state (org_id, device_id, device_num) '
          'VALUES (?, ?, ?) '
          'ON CONFLICT (org_id) DO UPDATE SET '
          'device_id = excluded.device_id, '
          'device_num = excluded.device_num',
          [device.orgId, device.id, device.deviceNum],
        );
      });

  @override
  Future<List<OutboxOpRecord>> loadOutboxOps() async {
    final rows = await (_db.select(_db.localOutboxOps)
          ..where((t) => t.status.isNotValue(OutboxStatus.done.dbValue))
          ..orderBy([(t) => OrderingTerm.asc(t.seqOrder)]))
        .get();
    return rows.map(_mapOutboxRow).toList(growable: false);
  }

  @override
  Future<void> updateOutboxStatus({
    required String operationId,
    required OutboxStatus status,
    String? lastError,
  }) async {
    await (_db.update(_db.localOutboxOps)
          ..where((t) => t.operationId.equals(operationId)))
        .write(
      LocalOutboxOpsCompanion(
        status: Value(status.dbValue),
        lastError: Value(lastError),
      ),
    );
  }

  @override
  Future<void> applyPulledBatch({
    required String orgId,
    required PullChangesBatch batch,
    required String syncedAtIso,
  }) =>
      _db.transaction(() async {
        for (final tableName in SyncTableNames.pullOrder) {
          final rows = batch.rowsByTable[tableName];
          if (rows == null || rows.isEmpty) continue;
          final table = _tablesByName[tableName];
          if (table == null) continue;
          for (final row in rows) {
            await _upsertRow(table, row);
          }
        }
        // Commit pull cursor strictly at the end of the transaction.
        await (_db.update(_db.localSyncState)
              ..where((t) => t.orgId.equals(orgId)))
            .write(
          LocalSyncStateCompanion(
            lastPulledSeq: Value(batch.upToSeq),
            lastSyncedAt: Value(syncedAtIso),
          ),
        );
      });

  Future<void> _upsertRow(
    TableInfo<Table, Object?> table,
    Map<String, Object?> row,
  ) async {
    final columns = <String>[];
    final values = <Object?>[];
    final colsByName = table.columnsByName;

    for (final entry in row.entries) {
      final col = colsByName[entry.key];
      if (col == null) continue; // Ignore unknown future server columns safely.
      columns.add(entry.key);
      values.add(_toSqliteValue(col, entry.value));
    }
    if (columns.isEmpty) return;

    final pkColumns = table.$primaryKey.map((c) => c.$name).toList();
    final colList = columns.join(', ');
    final placeholders = List.filled(columns.length, '?').join(', ');
    final pkList = pkColumns.join(', ');
    final updateColumns =
        columns.where((name) => !pkColumns.contains(name)).toList();

    final sql = updateColumns.isEmpty
        ? 'INSERT INTO ${table.actualTableName} ($colList) VALUES ($placeholders) '
            'ON CONFLICT ($pkList) DO NOTHING'
        : 'INSERT INTO ${table.actualTableName} ($colList) VALUES ($placeholders) '
            'ON CONFLICT ($pkList) DO UPDATE SET '
            '${updateColumns.map((c) => '$c = excluded.$c').join(', ')}';

    await _db.customStatement(sql, values);
  }

  Object? _toSqliteValue(GeneratedColumn col, Object? value) {
    if (value == null) return null;
    if (col.type == DriftSqlType.bool && value is bool) {
      return value ? 1 : 0;
    }
    if (value is Map || value is List) {
      return jsonEncode(value);
    }
    return value;
  }

  OutboxOpRecord _mapOutboxRow(LocalOutboxOp row) {
    final decodedPayload = jsonDecode(row.payloadJson);
    final payload = decodedPayload is Map
        ? decodedPayload.map((k, v) => MapEntry(k.toString(), v))
        : <String, Object?>{};
    return OutboxOpRecord(
      operationId: row.operationId,
      seqOrder: row.seqOrder,
      rpcName: row.rpcName,
      payload: payload,
      writes: _decodeStringSet(row.writesJson),
      needs: _decodeStringSet(row.needsJson),
      status: OutboxStatus.fromDb(row.status),
      lastError: row.lastError,
    );
  }

  Set<String> _decodeStringSet(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is List) {
      return decoded.whereType<String>().toSet();
    }
    return const {};
  }
}
