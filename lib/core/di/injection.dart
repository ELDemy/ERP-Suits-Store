import 'package:get_it/get_it.dart';

import '../../app/locale/cubit/locale_cubit.dart';
import '../../features/cashier/presentation/cubit/cashier_cubit.dart';
import '../database/app_database.dart';

void registerDependencies(GetIt container) {
  container.registerLazySingleton<AppDatabase>(
    AppDatabase.new,
    dispose: (db) => db.close(),
  );
  container.registerFactory<LocaleCubit>(LocaleCubit.new);
  container.registerFactory<CashierCubit>(CashierCubit.new);
}
