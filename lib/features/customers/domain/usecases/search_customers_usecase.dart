import '../../../../core/errors/result.dart';
import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

class SearchCustomersUseCase {
  const SearchCustomersUseCase(this._repository);
  final CustomerRepository _repository;

  Future<Result<List<CustomerEntity>>> call(String orgId, String rawQuery) =>
      _repository.search(orgId, rawQuery);
}

