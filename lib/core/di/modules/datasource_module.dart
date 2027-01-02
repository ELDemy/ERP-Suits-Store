import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../features/attachments/data/daos/attachment_dao.dart';
import '../../../features/attachments/data/datasources/attachment_local_datasource.dart';
import '../../../features/attachments/data/datasources/attachment_local_datasource_impl.dart';
import '../../../features/auth/data/daos/local_auth_pin_dao.dart';
import '../../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../../features/auth/data/datasources/auth_local_datasource_impl.dart';
import '../../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../../features/auth/data/datasources/supabase_auth_remote_datasource_impl.dart';
import '../../../features/cashbox/data/daos/cash_session_dao.dart';
import '../../../features/cashbox/data/datasources/cash_session_local_datasource.dart';
import '../../../features/cashbox/data/datasources/cash_session_local_datasource_impl.dart';
import '../../../features/catalog/data/daos/catalog_dao.dart';
import '../../../features/catalog/data/datasources/catalog_local_datasource.dart';
import '../../../features/catalog/data/datasources/catalog_local_datasource_impl.dart';
import '../../../features/catalog/data/datasources/catalog_remote_datasource.dart';
import '../../../features/catalog/data/datasources/supabase_catalog_remote_datasource_impl.dart';
import '../../../features/customers/data/daos/customer_dao.dart';
import '../../../features/customers/data/datasources/customer_local_datasource.dart';
import '../../../features/customers/data/datasources/customer_local_datasource_impl.dart';
import '../../../features/orders/data/daos/order_dao.dart';
import '../../../features/orders/data/datasources/order_local_datasource.dart';
import '../../../features/orders/data/datasources/order_local_datasource_impl.dart';
import '../../../features/payments/data/daos/payment_dao.dart';
import '../../../features/payments/data/datasources/payment_local_datasource.dart';
import '../../../features/payments/data/datasources/payment_local_datasource_impl.dart';
import '../../../features/workshop/data/daos/workshop_job_dao.dart';
import '../../../features/workshop/data/datasources/workshop_job_local_datasource.dart';
import '../../../features/workshop/data/datasources/workshop_job_local_datasource_impl.dart';

void registerDataSourceModule(
  GetIt container, {
  SharedPreferences? prefs,
  SupabaseClient? supabaseClient,
}) {
  container.registerLazySingleton<CustomerLocalDataSource>(
    () => CustomerLocalDataSourceImpl(container<CustomerDao>()),
  );
  container.registerLazySingleton<CatalogLocalDataSource>(
    () => CatalogLocalDataSourceImpl(container<CatalogDao>()),
  );
  container.registerLazySingleton<PaymentLocalDataSource>(
    () => PaymentLocalDataSourceImpl(container<PaymentDao>()),
  );
  container.registerLazySingleton<OrderLocalDataSource>(
    () => OrderLocalDataSourceImpl(container<OrderDao>()),
  );
  container.registerLazySingleton<CashSessionLocalDataSource>(
    () => CashSessionLocalDataSourceImpl(container<CashSessionDao>()),
  );
  container.registerLazySingleton<WorkshopJobLocalDataSource>(
    () => WorkshopJobLocalDataSourceImpl(container<WorkshopJobDao>()),
  );
  container.registerLazySingleton<AttachmentLocalDataSource>(
    () => AttachmentLocalDataSourceImpl(container<AttachmentDao>()),
  );
  container.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      dao: container<LocalAuthPinDao>(),
      prefs: prefs,
    ),
  );
  if (supabaseClient != null) {
    container.registerLazySingleton<AuthRemoteDataSource>(
      () => SupabaseAuthRemoteDataSourceImpl(supabaseClient),
    );
    container.registerLazySingleton<CatalogRemoteDataSource>(
      () => SupabaseCatalogRemoteDataSourceImpl(supabaseClient),
    );
  }
}

