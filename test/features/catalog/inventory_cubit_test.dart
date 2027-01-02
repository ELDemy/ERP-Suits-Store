import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/database/app_database.dart';
import 'package:suits_store/core/database/drift_transaction_runner.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/errors/result.dart';
import 'package:suits_store/core/sync/local_sequence_service.dart';
import 'package:suits_store/core/sync/outbox_writer.dart';
import 'package:suits_store/core/sync/sync_metadata.dart';
import 'package:suits_store/features/catalog/data/datasources/catalog_local_datasource_impl.dart';
import 'package:suits_store/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:suits_store/features/catalog/domain/params/catalog_params.dart';
import 'package:suits_store/features/catalog/domain/usecases/archive_product_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/archive_variant_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/change_unit_status_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_category_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_color_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_physical_unit_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_product_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_variant_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/get_unit_movements_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/get_variant_details_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/list_categories_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/list_colors_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/list_variant_cards_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/update_product_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/update_variant_usecase.dart';
import 'package:suits_store/features/catalog/presentation/cubit/inventory_cubit.dart';
import 'package:suits_store/features/catalog/presentation/cubit/inventory_state.dart';

void main() {
  test('InventoryCubit manages category, color, product, variant, units, and status',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    const orgId = '00000000-0000-4000-8000-000000000001';
    const branchId = '00000000-0000-4000-8000-000000000010';
    const empId = '00000000-0000-4000-8000-000000000020';
    const deviceId = '00000000-0000-4000-8000-000000000030';
    final now = DateTime.utc(2027, 1, 2).toIso8601String();
    const actor = ActingContext(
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
    await db.into(db.localSyncState).insert(
          LocalSyncStateCompanion.insert(
            orgId: orgId,
            deviceId: deviceId,
            deviceNum: 1,
          ),
        );

    final repo = CatalogRepositoryImpl(
      DriftTransactionRunner(db),
      CatalogLocalDataSourceImpl(db.catalogDao),
      OutboxWriter(db),
      LocalSequenceService(db),
    );
    final cubit = InventoryCubit(
      listCategories: ListCategoriesUseCase(repo),
      listColors: ListColorsUseCase(repo),
      listVariantCards: ListVariantCardsUseCase(repo),
      getVariantDetails: GetVariantDetailsUseCase(repo),
      createCategory: CreateCategoryUseCase(repo),
      createColor: CreateColorUseCase(repo),
      createProduct: CreateProductUseCase(repo),
      updateProduct: UpdateProductUseCase(repo),
      archiveProduct: ArchiveProductUseCase(repo),
      createVariant: CreateVariantUseCase(repo),
      updateVariant: UpdateVariantUseCase(repo),
      archiveVariant: ArchiveVariantUseCase(repo),
      createPhysicalUnit: CreatePhysicalUnitUseCase(repo),
      changeUnitStatus: ChangeUnitStatusUseCase(repo),
      getUnitMovements: GetUnitMovementsUseCase(repo),
    );
    addTearDown(cubit.close);

    await cubit.load(orgId: orgId, branchId: branchId);
    expect(cubit.state, isA<InventoryLoadedState>());

    final catRes = await cubit.createCategory(
      actor,
      const CreateCategoryParams(nameAr: 'بدل', nameEn: 'Suits', codePrefix: 'SUIT'),
    );
    final catId = (catRes as Success).data.id as String;

    final colRes = await cubit.createColor(
      actor,
      const CreateColorParams(name: 'أسود', code: 'BK'),
    );
    expect(colRes, isA<Success>());

    final varRes = await cubit.createProductWithVariant(
      actor: actor,
      productParams: CreateProductParams(
        categoryId: catId,
        name: 'Tuxedo',
        salePrice: 500000,
        isRentable: true,
        rentalPrice: 150000,
      ),
      color: 'أسود',
      size: '52',
    );
    final variantId = (varRes as Success).data.id as String;

    final addUnits = await cubit.addUnitsBatch(
      actor: actor,
      variantId: variantId,
      categoryPrefix: 'SUIT',
      variantCode: 'BK52',
      autoCount: 2,
    );
    expect((addUnits as Success<int>).data, 2);

    final loaded = cubit.state as InventoryLoadedState;
    expect(loaded.cards.single.availableCount, 2);

    final details = (await cubit.loadVariantDetails(
      orgId: orgId,
      branchId: branchId,
      variantId: variantId,
    ) as Success)
        .data;
    final unitId = details.units.first.id as String;

    await cubit.changeUnitStatus(
      actor,
      physicalUnitId: unitId,
      newStatus: PhysicalUnitStatus.retired,
      reason: StockMovementReason.retired,
    );
    final afterStatus = cubit.state as InventoryLoadedState;
    expect(afterStatus.cards.single.availableCount, 1);

    final movements = (await cubit.getUnitMovements(
      orgId: orgId,
      unitId: unitId,
    ) as Success)
        .data as List;
    expect(movements.length, 2);
  });
}

