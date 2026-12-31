import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../sync/secure_token_storage.dart';
import 'modules/cubit_module.dart';
import 'modules/dao_module.dart';
import 'modules/database_module.dart';
import 'modules/datasource_module.dart';
import 'modules/repository_module.dart';
import 'modules/sync_module.dart';
import 'modules/usecase_module.dart';

void registerDependencies(
  GetIt container, {
  SharedPreferences? prefs,
  SupabaseClient? supabaseClient,
  SecureTokenStorage? tokenStorage,
}) {
  registerDatabaseModule(container);
  registerDaoModule(container);
  registerDataSourceModule(
    container,
    prefs: prefs,
    supabaseClient: supabaseClient,
  );
  registerRepositoryModule(container);
  registerSyncModule(
    container,
    supabaseClient: supabaseClient,
    tokenStorage: tokenStorage,
  );
  registerUseCaseModule(container);
  registerCubitModule(container, prefs: prefs);
}
