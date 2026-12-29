import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/database/app_database.dart';
import 'package:suits_store/core/sync/local_sequence_service.dart';

void main() {
  late AppDatabase db;
  late LocalSequenceService sequences;

  setUp(() async {
    db = AppDatabase.inMemory();
    sequences = LocalSequenceService(db);
    await db.into(db.localSyncState).insert(
          LocalSyncStateCompanion.insert(
            orgId: 'org-1',
            deviceId: 'dev-1',
            deviceNum: 2,
          ),
        );
  });

  tearDown(() => db.close());

  test('issues monotonic invoice numbers with fixed-width padding', () async {
    final first = await sequences.nextInvoiceNumber(
      orgId: 'org-1',
      branchNum: 1,
    );
    final second = await sequences.nextInvoiceNumber(
      orgId: 'org-1',
      branchNum: 1,
    );
    expect(first, '01002000001');
    expect(second, '01002000002');
  });

  test('issues per-variant auto-barcodes with fixed-width device+seq', () async {
    final a1 = await sequences.nextAutoBarcode(
      orgId: 'org-1',
      categoryPrefix: 'SUIT',
      variantCode: 'NV52',
    );
    final a2 = await sequences.nextAutoBarcode(
      orgId: 'org-1',
      categoryPrefix: 'SUIT',
      variantCode: 'NV52',
    );
    final b1 = await sequences.nextAutoBarcode(
      orgId: 'org-1',
      categoryPrefix: 'SHRT',
      variantCode: 'WH42',
    );
    expect(a1, 'SUIT-NV520200001');
    expect(a2, 'SUIT-NV520200002');
    expect(b1, 'SHRT-WH420200001');
  });

  test('throws StateError when local_sync_state is missing', () async {
    expect(
      () => sequences.nextInvoiceNumber(orgId: 'missing-org', branchNum: 1),
      throwsStateError,
    );
  });
}

