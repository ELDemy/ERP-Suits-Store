import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/locale/cubit/locale_cubit.dart';
import '../../features/cashier/presentation/cubit/cashier_cubit.dart';
import '../../shared/design_system/density/cubit/display_density_cubit.dart';
import '../../shared/design_system/density/display_density_store.dart';
import '../database/app_database.dart';

void registerDependencies(GetIt container, {SharedPreferences? prefs}) {
  container.registerLazySingleton<AppDatabase>(
    AppDatabase.new,
    dispose: (db) => db.close(),
  );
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
}
