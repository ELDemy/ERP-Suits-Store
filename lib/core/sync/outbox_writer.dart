import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../domain/erp_enums.dart';
import 'sync_metadata.dart';

/// Writes transactional outbox entries into `local_outbox_ops`.
///
/// Always invoke inside the same `db.transaction(...)` as the business write
/// so a crash can never persist a record without its queued sync operation.
class OutboxWriter {
  const OutboxWriter(this._db);

  final AppDatabase _db;

  Future<String> enqueue({
    required ActingContext actor,
    required String rpcName,
    required Map<String, Object?> payload,
    required Iterable<String> writes,
    Iterable<String> needs = const [],
    String? operationId,
    bool includeBranch = true,
  }) async {
    final id = operationId ?? ActingContext.newId();
    final maxRow = await (_db.select(_db.localOutboxOps)
          ..orderBy([(t) => OrderingTerm.desc(t.seqOrder)])
          ..limit(1))
        .getSingleOrNull();
    final nextSeq = (maxRow?.seqOrder ?? 0) + 1;
    final writeList = writes.toSet().toList()..sort();
    final needList = needs.toSet().toList()..sort();

    await _db.into(_db.localOutboxOps).insert(
          LocalOutboxOpsCompanion.insert(
            operationId: id,
            seqOrder: nextSeq,
            rpcName: rpcName,
            payloadJson: jsonEncode(payload),
            writesJson: jsonEncode(writeList),
            needsJson: jsonEncode(needList),
            status: OutboxStatus.pending.dbValue,
            employeeId: actor.employeeId,
            branchId: Value(includeBranch ? actor.branchId : null),
            createdAt: actor.nowIso(),
          ),
        );
    return id;
  }
}

