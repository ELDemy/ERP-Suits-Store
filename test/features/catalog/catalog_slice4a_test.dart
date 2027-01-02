import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/database/app_database.dart';
import 'package:suits_store/core/database/drift_transaction_runner.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/errors/app_error.dart';
import 'package:suits_store/core/errors/result.dart';
import 'package:suits_store/core/sync/local_sequence_service.dart';
import 'package:suits_store/core/sync/outbox_writer.dart';
import 'package:suits_store/core/sync/sync_constants.dart';
import 'package:suits_store/core/sync/sync_metadata.dart';
import 'package:suits_store/features/catalog/data/datasources/catalog_local_datasource_impl.dart';
import 'package:suits_store/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:suits_store/features/catalog/domain/params/catalog_params.dart';
import 'package:suits_store/features/catalog/domain/usecases/archive_product_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_color_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/get_variant_details_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/list_colors_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/list_variant_cards_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/seed_starter_catalog_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/update_product_usecase.dart';

void main() {
  late AppDatabase db;
  late CatalogRepositoryImpl repo;
  late ActingContext actor;

  const orgId = '00000000-0000-4000-8000-000000000001';
  const branchId = '00000000-0000-4000-8000-000000000010';
  const branch2Id = '00000000-0000-4000-8000-000000000011';
  const empId = '00000000-0000-4000-8000-000000000020';
  const deviceId = '00000000-0000-4000-8000-000000000030';

  setUp(() async {
    db = AppDatabase.inMemory();
    final now = DateTime.utc(2027, 1, 2).toIso8601String();
    actor = ActingContext(
      orgId: orgId,
      branchId: branchId,
      employeeId: empId,
      deviceId: deviceId,
      clock: () => DateTime.utc(2027, 1, 2, 10),
    );
    await db.into(db.organizations).insert(
          OrganizationsCompanion.insert(
            id: orgId,
            name: 'Five Star',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.branches).insert(
          BranchesCompanion.insert(
            id: branchId,
            orgId: orgId,
            name: 'Main',
            branchNum: 1,
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.branches).insert(
          BranchesCompanion.insert(
            id: branch2Id,
            orgId: orgId,
            name: 'Second',
            branchNum: 2,
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.localSyncState).insert(
          LocalSyncStateCompanion.insert(
            orgId: orgId,
            deviceId: deviceId,
            deviceNum: 1,
          ),
        );
    repo = CatalogRepositoryImpl(
      DriftTransactionRunner(db),
      CatalogLocalDataSourceImpl(db.catalogDao),
      OutboxWriter(db),
      LocalSequenceService(db),
    );
  });

  tearDown(() => db.close());

  test('createColor persists, enqueues outbox op, and rejects duplicates',
      () async {
    final createColor = CreateColorUseCase(repo);
    final listColors = ListColorsUseCase(repo);

    final first = await createColor(
      actor,
      const CreateColorParams(name: 'أسود', code: 'bk'),
    );
    expect(first, isA<Success>());

    final duplicate = await createColor(
      actor,
      const CreateColorParams(name: 'اسود'),
    );
    expect(duplicate, isA<Failure>());
    expect((duplicate as Failure).error, isA<DuplicateColorError>());

    final colors = await listColors(orgId);
    expect(colors, isA<Success>());
    final colorList = (colors as Success).data;
    expect(colorList.length, 1);
    expect(colorList.first.code, 'BK');

    final outbox = await db.select(db.localOutboxOps).get();
    expect(outbox.single.rpcName, SyncRpcNames.upsertProductColor);
  });

  test('SeedStarterCatalogUseCase is idempotent and populates branch counts',
      () async {
    final seed = SeedStarterCatalogUseCase(repo);
    final listCards = ListVariantCardsUseCase(repo);
    final getDetails = GetVariantDetailsUseCase(repo);

    final firstRun = await seed(actor);
    expect(firstRun, isA<Success<int>>());
    final firstCount = (firstRun as Success<int>).data;
    expect(firstCount, 27);

    final outboxCountAfterFirst = (await db.select(db.localOutboxOps).get()).length;

    // Second run must be a no-op (zero extra rows, zero extra outbox ops).
    final secondRun = await seed(actor);
    expect((secondRun as Success<int>).data, 0);
    expect(
      (await db.select(db.localOutboxOps).get()).length,
      outboxCountAfterFirst,
    );

    final branch1Res = await listCards(orgId: orgId, branchId: branchId);
    final branch1Cards = (branch1Res as Success).data as List<dynamic>;
    expect(branch1Cards.length, 12);
    expect(branch1Cards.every((c) => (c.availableCount as int) >= 2), isTrue);

    final branch2Res = await listCards(orgId: orgId, branchId: branch2Id);
    final branch2Cards = (branch2Res as Success).data as List<dynamic>;
    expect(branch2Cards.length, 12);
    expect(branch2Cards.every((c) => (c.availableCount as int) == 0), isTrue);

    final firstVariantId = branch1Cards.first.variant.id as String;
    final detailsRes = await getDetails(
      orgId: orgId,
      branchId: branchId,
      variantId: firstVariantId,
    );
    final details = (detailsRes as Success).data;
    expect(details, isNotNull);
    expect(details.units.length, details.card.availableCount);
    expect(
      details.units.every((u) => u.status == PhysicalUnitStatus.available),
      isTrue,
    );
  });

  test('updateProduct and archiveProduct update Drift and enqueue outbox',
      () async {
    final seed = SeedStarterCatalogUseCase(repo);
    await seed(actor);
    final listCards = ListVariantCardsUseCase(repo);
    final cards =
        (await listCards(orgId: orgId, branchId: branchId) as Success).data;
    final target = cards.first.product;

    final updateProduct = UpdateProductUseCase(repo);
    final res = await updateProduct(
      actor,
      UpdateProductParams(
        id: target.id,
        categoryId: target.categoryId,
        name: 'Updated Name',
        salePrice: 99900,
      ),
    );
    expect(res, isA<Success<void>>());

    final updatedRow = await db.catalogDao.getProductById(target.id);
    expect(updatedRow.name, 'Updated Name');
    expect(updatedRow.salePrice, 99900);

    final archiveProduct = ArchiveProductUseCase(repo);
    final archRes = await archiveProduct(actor: actor, productId: target.id);
    expect(archRes, isA<Success<void>>());

    final afterCards =
        (await listCards(orgId: orgId, branchId: branchId) as Success).data;
    expect(afterCards.length, cards.length - 1);
    final archivedRow = await db.catalogDao.getProductById(target.id);
    expect(archivedRow.archivedAt, isNotNull);

    final outboxOps = await db.select(db.localOutboxOps).get();
    expect(
      outboxOps.where((op) => op.rpcName == SyncRpcNames.upsertProduct).length,
      greaterThanOrEqualTo(3),
    );
    expect(
      Value(archivedRow.archivedAt).value,
      isNotNull,
    );
  });

  test('getVariantDetails hides sold units and flags currently rented pieces',
      () async {
    final seed = SeedStarterCatalogUseCase(repo);
    await seed(actor);
    final listCards = ListVariantCardsUseCase(repo);
    final cards =
        (await listCards(orgId: orgId, branchId: branchId) as Success).data
            as List<dynamic>;
    final variantId = cards.first.variant.id as String;
    final units = await db.catalogDao.listUnitsForVariant(
      orgId: orgId,
      variantId: variantId,
      branchId: branchId,
    );
    expect(units.length, greaterThanOrEqualTo(2));

    // Mark unit 0 as sold.
    await db.catalogDao.updateUnitById(
      units[0].id,
      PhysicalUnitsCompanion(status: Value(PhysicalUnitStatus.sold.dbValue)),
    );

    // Mark unit 1 as currently handed out on a rental line.
    final now = DateTime.utc(2027, 1, 2).toIso8601String();
    await db.into(db.customers).insert(
          CustomersCompanion.insert(
            id: '00000000-0000-4000-8000-000000000099',
            orgId: orgId,
            name: 'Test Customer',
            nameSearch: 'test customer',
            primaryPhone: '01000000000',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.orders).insert(
          OrdersCompanion.insert(
            id: '00000000-0000-4000-8000-000000000098',
            orgId: orgId,
            branchId: branchId,
            customerId: '00000000-0000-4000-8000-000000000099',
            orderType: OrderType.rental.dbValue,
            invoiceNumber: 'INV-001',
            subtotal: 10000,
            totalAmount: 10000,
            status: OrderStatus.active.dbValue,
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.orderLines).insert(
          OrderLinesCompanion.insert(
            id: '00000000-0000-4000-8000-000000000097',
            orgId: orgId,
            branchId: branchId,
            orderId: '00000000-0000-4000-8000-000000000098',
            physicalUnitId: Value(units[1].id),
            unitPrice: 10000,
            stage: OrderLineStage.handedOver.dbValue,
            createdAt: now,
            editedAt: now,
          ),
        );

    final getDetails = GetVariantDetailsUseCase(repo);
    final res = await getDetails(
      orgId: orgId,
      branchId: branchId,
      variantId: variantId,
    );
    final details = (res as Success).data;
    expect(details, isNotNull);
    expect(
      details.displayableUnits.any((u) => u.id == units[0].id),
      isFalse,
    );
    expect(
      details.displayableUnits.any((u) => u.id == units[1].id),
      isTrue,
    );
    expect(details.rentedUnitIds, contains(units[1].id));
  });
}

