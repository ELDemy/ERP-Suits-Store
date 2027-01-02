import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/database/app_database.dart';
import 'package:suits_store/core/database/drift_transaction_runner.dart';
import 'package:suits_store/core/sync/local_sequence_service.dart';
import 'package:suits_store/core/sync/outbox_writer.dart';
import 'package:suits_store/core/sync/sync_metadata.dart';
import 'package:suits_store/features/catalog/data/datasources/catalog_local_datasource_impl.dart';
import 'package:suits_store/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:suits_store/features/catalog/domain/usecases/get_other_branch_unit_counts_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/get_variant_details_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/list_categories_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/list_variant_cards_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/seed_starter_catalog_usecase.dart';
import 'package:suits_store/features/catalog/presentation/cubit/catalog_browser_cubit.dart';
import 'package:suits_store/features/catalog/presentation/cubit/catalog_browser_state.dart';
import 'package:suits_store/features/catalog/presentation/cubit/product_details_cubit.dart';
import 'package:suits_store/features/catalog/presentation/cubit/product_details_state.dart';

void main() {
  late AppDatabase db;
  late CatalogRepositoryImpl repo;
  late ActingContext actor;

  const orgId = '00000000-0000-4000-8000-000000000001';
  const branchId = '00000000-0000-4000-8000-000000000010';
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
            id: '00000000-0000-4000-8000-000000000011',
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

  test('CatalogBrowserCubit & ProductDetailsCubit emit sealed states through seed', () async {
    final browser = CatalogBrowserCubit(
      listCategories: ListCategoriesUseCase(repo),
      listVariantCards: ListVariantCardsUseCase(repo),
      seedStarterCatalog: SeedStarterCatalogUseCase(repo),
    );
    addTearDown(browser.close);

    expect(browser.state, isA<CatalogBrowserLoadingState>());

    await browser.load(orgId: orgId, branchId: branchId);
    expect(browser.state, isA<CatalogBrowserLoadedState>());
    expect((browser.state as CatalogBrowserLoadedState).cards, isEmpty);

    await browser.seedStarterCatalog(actor);
    final loaded = browser.state as CatalogBrowserLoadedState;
    expect(loaded.cards.length, 12);
    expect(loaded.seededUnitsCount, 27);

    final detailsCubit = ProductDetailsCubit(
      getVariantDetails: GetVariantDetailsUseCase(repo),
      getOtherBranchUnitCounts: GetOtherBranchUnitCountsUseCase(repo),
    );
    addTearDown(detailsCubit.close);

    await detailsCubit.load(
      orgId: orgId,
      branchId: branchId,
      variantId: loaded.cards.first.variant.id,
    );
    expect(detailsCubit.state, isA<ProductDetailsLoadedState>());
    final details = (detailsCubit.state as ProductDetailsLoadedState).details;
    expect(details.displayableUnits, isNotEmpty);

    await detailsCubit.checkOtherBranches();
    final afterCheck = detailsCubit.state as ProductDetailsLoadedState;
    expect(afterCheck.otherBranchCounts, isNotNull);
    expect(afterCheck.otherBranchCounts!.single.branchName, 'Second');
    expect(afterCheck.otherBranchCounts!.single.availableCount, 0);

    await detailsCubit.load(
      orgId: orgId,
      branchId: branchId,
      variantId: 'missing-id',
    );
    expect(detailsCubit.state, isA<ProductDetailsNotFoundState>());
  });
}

