import 'package:get_it/get_it.dart';

import '../../../features/attachments/data/datasources/attachment_local_datasource.dart';
import '../../../features/attachments/data/repositories/attachment_repository_impl.dart';
import '../../../features/attachments/domain/repositories/attachment_repository.dart';
import '../../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../../features/auth/domain/repositories/auth_repository.dart';
import '../../../features/cashbox/data/datasources/cash_session_local_datasource.dart';
import '../../../features/cashbox/data/repositories/cash_session_repository_impl.dart';
import '../../../features/cashbox/domain/repositories/cash_session_repository.dart';
import '../../../features/catalog/data/datasources/catalog_local_datasource.dart';
import '../../../features/catalog/data/datasources/catalog_remote_datasource.dart';
import '../../../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../../../features/catalog/domain/repositories/catalog_repository.dart';
import '../../../features/customers/data/datasources/customer_local_datasource.dart';
import '../../../features/customers/data/repositories/customer_repository_impl.dart';
import '../../../features/customers/domain/repositories/customer_repository.dart';
import '../../../features/orders/data/datasources/order_local_datasource.dart';
import '../../../features/orders/data/repositories/order_repository_impl.dart';
import '../../../features/orders/domain/repositories/order_repository.dart';
import '../../../features/payments/data/datasources/payment_local_datasource.dart';
import '../../../features/payments/data/repositories/payment_repository_impl.dart';
import '../../../features/payments/domain/repositories/payment_repository.dart';
import '../../../features/workshop/data/datasources/workshop_job_local_datasource.dart';
import '../../../features/workshop/data/repositories/workshop_job_repository_impl.dart';
import '../../../features/workshop/domain/repositories/workshop_job_repository.dart';
import '../../database/transaction_runner.dart';
import '../../sync/local_sequence_service.dart';
import '../../sync/outbox_writer.dart';

void registerRepositoryModule(GetIt container) {
  container.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(
      container<TransactionRunner>(),
      container<CustomerLocalDataSource>(),
      container<OutboxWriter>(),
    ),
  );
  container.registerLazySingleton<CatalogRepository>(
    () => CatalogRepositoryImpl(
      container<TransactionRunner>(),
      container<CatalogLocalDataSource>(),
      container<OutboxWriter>(),
      container<LocalSequenceService>(),
      remote: container.isRegistered<CatalogRemoteDataSource>()
          ? container<CatalogRemoteDataSource>()
          : null,
    ),
  );
  container.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(
      container<TransactionRunner>(),
      container<PaymentLocalDataSource>(),
      container<OutboxWriter>(),
    ),
  );
  container.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(
      container<TransactionRunner>(),
      container<OrderLocalDataSource>(),
      container<OutboxWriter>(),
      container<LocalSequenceService>(),
      container<PaymentRepository>(),
    ),
  );
  container.registerLazySingleton<CashSessionRepository>(
    () => CashSessionRepositoryImpl(
      container<TransactionRunner>(),
      container<CashSessionLocalDataSource>(),
      container<OutboxWriter>(),
    ),
  );
  container.registerLazySingleton<WorkshopJobRepository>(
    () => WorkshopJobRepositoryImpl(
      container<TransactionRunner>(),
      container<WorkshopJobLocalDataSource>(),
      container<OutboxWriter>(),
      container<OrderRepository>(),
    ),
  );
  container.registerLazySingleton<AttachmentRepository>(
    () => AttachmentRepositoryImpl(
      container<TransactionRunner>(),
      container<AttachmentLocalDataSource>(),
      container<OutboxWriter>(),
    ),
  );
  container.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      local: container<AuthLocalDataSource>(),
      remote: container.isRegistered<AuthRemoteDataSource>()
          ? container<AuthRemoteDataSource>()
          : null,
    ),
  );
}
