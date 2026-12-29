import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../params/customer_params.dart';
import '../repositories/customer_repository.dart';

class UpdateCustomerUseCase {
  const UpdateCustomerUseCase(this._repository);
  final CustomerRepository _repository;

  Future<Result<void>> call(
    ActingContext actor,
    UpdateCustomerParams params,
  ) =>
      _repository.updateCustomer(actor, params);
}
