import '../../../../core/errors/result.dart';
import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

class FindCustomersByPhoneUseCase {
  const FindCustomersByPhoneUseCase(this._repository);
  final CustomerRepository _repository;

  Future<Result<List<CustomerEntity>>> call(String orgId, String rawPhone) =>
      _repository.findByPhone(orgId, rawPhone);
}

