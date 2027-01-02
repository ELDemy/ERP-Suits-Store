import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/locale/cubit/locale_cubit.dart';
import '../../../features/auth/domain/usecases/restore_session_usecase.dart';
import '../../../features/auth/domain/usecases/sign_in_with_email_usecase.dart';
import '../../../features/auth/domain/usecases/sign_in_with_username_usecase.dart';
import '../../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../../features/cashier/presentation/cubit/cashier_cubit.dart';
import '../../../features/catalog/domain/usecases/archive_product_usecase.dart';
import '../../../features/catalog/domain/usecases/archive_variant_usecase.dart';
import '../../../features/catalog/domain/usecases/change_unit_status_usecase.dart';
import '../../../features/catalog/domain/usecases/create_category_usecase.dart';
import '../../../features/catalog/domain/usecases/create_color_usecase.dart';
import '../../../features/catalog/domain/usecases/create_physical_unit_usecase.dart';
import '../../../features/catalog/domain/usecases/create_product_usecase.dart';
import '../../../features/catalog/domain/usecases/create_variant_usecase.dart';
import '../../../features/catalog/domain/usecases/get_other_branch_unit_counts_usecase.dart';
import '../../../features/catalog/domain/usecases/get_unit_movements_usecase.dart';
import '../../../features/catalog/domain/usecases/get_variant_details_usecase.dart';
import '../../../features/catalog/domain/usecases/list_categories_usecase.dart';
import '../../../features/catalog/domain/usecases/list_colors_usecase.dart';
import '../../../features/catalog/domain/usecases/list_variant_cards_usecase.dart';
import '../../../features/catalog/domain/usecases/seed_starter_catalog_usecase.dart';
import '../../../features/catalog/domain/usecases/update_product_usecase.dart';
import '../../../features/catalog/domain/usecases/update_variant_usecase.dart';
import '../../../features/catalog/presentation/cubit/catalog_browser_cubit.dart';
import '../../../features/catalog/presentation/cubit/inventory_cubit.dart';
import '../../../features/catalog/presentation/cubit/product_details_cubit.dart';
import '../../../features/sync/domain/usecases/get_sync_status_usecase.dart';
import '../../../features/sync/domain/usecases/register_device_usecase.dart';
import '../../../features/sync/domain/usecases/run_full_sync_usecase.dart';
import '../../../features/sync/presentation/cubit/sync_status_cubit.dart';
import '../../../shared/design_system/density/cubit/display_density_cubit.dart';
import '../../../shared/design_system/density/display_density_store.dart';
import '../../../shared/design_system/density/in_memory_display_density_store.dart';
import '../../../shared/design_system/density/shared_preferences_display_density_store.dart';

void registerCubitModule(GetIt container, {SharedPreferences? prefs}) {
  container.registerLazySingleton<DisplayDensityStore>(
    () => prefs == null
        ? InMemoryDisplayDensityStore()
        : SharedPreferencesDisplayDensityStore(prefs),
  );
  container.registerFactory<LocaleCubit>(LocaleCubit.new);
  container.registerFactory<DisplayDensityCubit>(
    () => DisplayDensityCubit(container<DisplayDensityStore>()),
  );
  container.registerFactory<CashierCubit>(CashierCubit.new);
  container.registerFactory<CatalogBrowserCubit>(
    () => CatalogBrowserCubit(
      listCategories: container<ListCategoriesUseCase>(),
      listVariantCards: container<ListVariantCardsUseCase>(),
      seedStarterCatalog: container<SeedStarterCatalogUseCase>(),
    ),
  );
  container.registerFactory<ProductDetailsCubit>(
    () => ProductDetailsCubit(
      getVariantDetails: container<GetVariantDetailsUseCase>(),
      getOtherBranchUnitCounts: container<GetOtherBranchUnitCountsUseCase>(),
    ),
  );
  container.registerFactory<InventoryCubit>(
    () => InventoryCubit(
      listCategories: container<ListCategoriesUseCase>(),
      listColors: container<ListColorsUseCase>(),
      listVariantCards: container<ListVariantCardsUseCase>(),
      getVariantDetails: container<GetVariantDetailsUseCase>(),
      createCategory: container<CreateCategoryUseCase>(),
      createColor: container<CreateColorUseCase>(),
      createProduct: container<CreateProductUseCase>(),
      updateProduct: container<UpdateProductUseCase>(),
      archiveProduct: container<ArchiveProductUseCase>(),
      createVariant: container<CreateVariantUseCase>(),
      updateVariant: container<UpdateVariantUseCase>(),
      archiveVariant: container<ArchiveVariantUseCase>(),
      createPhysicalUnit: container<CreatePhysicalUnitUseCase>(),
      changeUnitStatus: container<ChangeUnitStatusUseCase>(),
      getUnitMovements: container<GetUnitMovementsUseCase>(),
    ),
  );
  container.registerFactory<AuthCubit>(
    () => AuthCubit(
      restoreSession: container<RestoreSessionUseCase>(),
      signInWithEmail: container<SignInWithEmailUseCase>(),
      signInWithUsername: container<SignInWithUsernameUseCase>(),
      signOut: container<SignOutUseCase>(),
    ),
  );
  container.registerFactory<SyncStatusCubit>(
    () => SyncStatusCubit(
      getSyncStatus: container<GetSyncStatusUseCase>(),
      registerDevice: container<RegisterDeviceUseCase>(),
      runFullSync: container<RunFullSyncUseCase>(),
    ),
  );
}

