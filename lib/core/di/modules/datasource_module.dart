import 'package:get_it/get_it.dart';

import '../../../features/attachments/data/daos/attachment_dao.dart';
import '../../../features/attachments/data/datasources/attachment_local_datasource.dart';
import '../../../features/attachments/data/datasources/attachment_local_datasource_impl.dart';
import '../../../features/cashbox/data/daos/cash_session_dao.dart';
import '../../../features/cashbox/data/datasources/cash_session_local_datasource.dart';
import '../../../features/cashbox/data/datasources/cash_session_local_datasource_impl.dart';
import '../../../features/catalog/data/daos/catalog_dao.dart';
import '../../../features/catalog/data/datasources/catalog_local_datasource.dart';
import '../../../features/catalog/data/datasources/catalog_local_datasource_impl.dart';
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

void registerDataSourceModule(GetIt container) {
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
}

