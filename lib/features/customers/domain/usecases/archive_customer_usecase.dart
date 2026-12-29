import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../repositories/customer_repository.dart';

class ArchiveCustomerUseCase {
  const ArchiveCustomerUseCase(this._repository);
  final CustomerRepository _repository;

  Future<Result<void>> call({
    required ActingContext actor,
    required String customerId,
  }) =>
      _repository.archiveCustomer(actor: actor, customerId: customerId);
}

