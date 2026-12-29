import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/customer_entity.dart';
import '../params/customer_params.dart';
import '../repositories/customer_repository.dart';

class CreateCustomerUseCase {
  const CreateCustomerUseCase(this._repository);
  final CustomerRepository _repository;

  Future<Result<CustomerEntity>> call(
    ActingContext actor,
    CreateCustomerParams params,
  ) =>
      _repository.createCustomer(actor, params);
}
