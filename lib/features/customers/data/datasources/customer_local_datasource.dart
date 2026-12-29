import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/customer_entity.dart';

abstract interface class CustomerLocalDataSource {
  Future<CustomerEntity> insert(CustomerEntity customer);
  Future<CustomerEntity?> findById({required String orgId, required String id});
  Future<void> update(CustomerEntity customer);
  Future<void> archive({
    required String customerId,
    required ActingContext actor,
    required String archivedAt,
  });
  Future<List<CustomerEntity>> findByPhone({
    required String orgId,
    required String normalizedPhone,
  });
  Future<List<CustomerEntity>> listActive(String orgId);
  Future<List<CustomerEntity>> searchActive({
    required String orgId,
    required String normalizedQuery,
  });
}
