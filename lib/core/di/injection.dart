import 'package:get_it/get_it.dart';

import '../../app/locale/locale_cubit.dart';
import '../../features/cashier/cashier_cubit.dart';

void registerDependencies(GetIt container) {
  container.registerFactory<LocaleCubit>(LocaleCubit.new);
  container.registerFactory<CashierCubit>(CashierCubit.new);
}
