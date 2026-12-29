import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../domain/identifiers.dart';

/// Allocates offline-safe invoice numbers and auto-barcodes inside
/// `local_sync_state`. Always call inside a Drift transaction.
class LocalSequenceService {
  const LocalSequenceService(this._db);

  final AppDatabase _db;

  Future<String> nextInvoiceNumber({
    required String orgId,
    required int branchNum,
  }) async {
    final state = await _requireState(orgId);
    final nextSeq = state.invoiceSeq + 1;
    final formatted = formatInvoiceNumber(
      branchNum: branchNum,
      deviceNum: state.deviceNum,
      sequence: nextSeq,
    );
    await (_db.update(_db.localSyncState)
          ..where((t) => t.orgId.equals(orgId)))
        .write(LocalSyncStateCompanion(invoiceSeq: Value(nextSeq)));
    return formatted;
  }

  Future<String> nextAutoBarcode({
    required String orgId,
    required String categoryPrefix,
    required String variantCode,
    String? counterKey,
  }) async {
    final state = await _requireState(orgId);
    final decoded = jsonDecode(state.barcodeSeqsJson) as Map<String, dynamic>;
    final key = counterKey ??
        '${categoryPrefix.trim().toUpperCase()}-${variantCode.trim().toUpperCase()}';
    final current = (decoded[key] as num?)?.toInt() ?? 0;
    final nextSeq = current + 1;
    final formatted = formatAutoBarcode(
      categoryPrefix: categoryPrefix,
      variantCode: variantCode,
      deviceNum: state.deviceNum,
      sequence: nextSeq,
    );
    decoded[key] = nextSeq;
    await (_db.update(_db.localSyncState)
          ..where((t) => t.orgId.equals(orgId)))
        .write(
      LocalSyncStateCompanion(barcodeSeqsJson: Value(jsonEncode(decoded))),
    );
    return formatted;
  }

  Future<LocalSyncStateData> _requireState(String orgId) async {
    final row = await (_db.select(_db.localSyncState)
          ..where((t) => t.orgId.equals(orgId)))
        .getSingleOrNull();
    if (row == null) {
      throw StateError(
        'local_sync_state is not initialized for org "$orgId". '
        'Provision the device before issuing invoice numbers or barcodes.',
      );
    }
    return row;
  }
}
