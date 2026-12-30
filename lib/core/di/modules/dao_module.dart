import 'package:get_it/get_it.dart';

import '../../../features/attachments/data/daos/attachment_dao.dart';
import '../../../features/auth/data/daos/local_auth_pin_dao.dart';
import '../../../features/cashbox/data/daos/cash_session_dao.dart';
import '../../../features/catalog/data/daos/catalog_dao.dart';
import '../../../features/customers/data/daos/customer_dao.dart';
import '../../../features/orders/data/daos/order_dao.dart';
import '../../../features/payments/data/daos/payment_dao.dart';
import '../../../features/workshop/data/daos/workshop_job_dao.dart';
import '../../database/app_database.dart';

void registerDaoModule(GetIt container) {
  container.registerLazySingleton<CustomerDao>(
    () => container<AppDatabase>().customerDao,
  );
  container.registerLazySingleton<CatalogDao>(
    () => container<AppDatabase>().catalogDao,
  );
  container.registerLazySingleton<PaymentDao>(
    () => container<AppDatabase>().paymentDao,
  );
  container.registerLazySingleton<OrderDao>(
    () => container<AppDatabase>().orderDao,
  );
  container.registerLazySingleton<CashSessionDao>(
    () => container<AppDatabase>().cashSessionDao,
  );
  container.registerLazySingleton<WorkshopJobDao>(
    () => container<AppDatabase>().workshopJobDao,
  );
  container.registerLazySingleton<AttachmentDao>(
    () => container<AppDatabase>().attachmentDao,
  );
  container.registerLazySingleton<LocalAuthPinDao>(
    () => container<AppDatabase>().localAuthPinDao,
  );
}

