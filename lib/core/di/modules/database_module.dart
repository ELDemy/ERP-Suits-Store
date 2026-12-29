import 'package:get_it/get_it.dart';

import '../../database/app_database.dart';
import '../../database/drift_transaction_runner.dart';
import '../../database/transaction_runner.dart';
import '../../sync/local_sequence_service.dart';
import '../../sync/outbox_writer.dart';

void registerDatabaseModule(GetIt container) {
  container.registerLazySingleton<AppDatabase>(
    AppDatabase.new,
    dispose: (db) => db.close(),
  );
  container.registerLazySingleton<TransactionRunner>(
    () => DriftTransactionRunner(container<AppDatabase>()),
  );
  container.registerLazySingleton<OutboxWriter>(
    () => OutboxWriter(container<AppDatabase>()),
  );
  container.registerLazySingleton<LocalSequenceService>(
    () => LocalSequenceService(container<AppDatabase>()),
  );
}
