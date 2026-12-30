import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/locale/cubit/locale_cubit.dart';
import '../../../features/auth/domain/usecases/restore_session_usecase.dart';
import '../../../features/auth/domain/usecases/set_pin_usecase.dart';
import '../../../features/auth/domain/usecases/sign_in_with_email_usecase.dart';
import '../../../features/auth/domain/usecases/sign_in_with_username_usecase.dart';
import '../../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../../features/auth/domain/usecases/unlock_with_pin_usecase.dart';
import '../../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../../features/cashier/presentation/cubit/cashier_cubit.dart';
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
  container.registerFactory<AuthCubit>(
    () => AuthCubit(
      restoreSession: container<RestoreSessionUseCase>(),
      signInWithEmail: container<SignInWithEmailUseCase>(),
      signInWithUsername: container<SignInWithUsernameUseCase>(),
      unlockWithPin: container<UnlockWithPinUseCase>(),
      setPin: container<SetPinUseCase>(),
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

