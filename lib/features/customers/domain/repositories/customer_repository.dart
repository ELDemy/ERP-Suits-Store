import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/customer_entity.dart';
import '../params/customer_params.dart';

abstract interface class CustomerRepository {
  Future<Result<CustomerEntity>> createCustomer(
    ActingContext actor,
    CreateCustomerParams params,
  );

  Future<Result<void>> updateCustomer(
    ActingContext actor,
    UpdateCustomerParams params,
  );

  Future<Result<void>> archiveCustomer({
    required ActingContext actor,
    required String customerId,
  });

  Future<Result<List<CustomerEntity>>> findByPhone(
    String orgId,
    String rawPhone,
  );

  Future<Result<List<CustomerEntity>>> search(String orgId, String rawQuery);
}
