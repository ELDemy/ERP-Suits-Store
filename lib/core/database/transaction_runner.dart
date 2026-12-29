/// Abstraction allowing repositories to run atomic transactions without
/// importing `package:drift` or holding a direct `AppDatabase` reference.
abstract interface class TransactionRunner {
  Future<T> run<T>(Future<T> Function() action);
}
