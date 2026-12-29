import '../../../../core/errors/result.dart';
import '../repositories/order_repository.dart';

class RecalculateLineBlockingIntervalUseCase {
  const RecalculateLineBlockingIntervalUseCase(this._repository);
  final OrderRepository _repository;

  Future<Result<void>> call(String orderLineId) =>
      _repository.recalculateLineBlockingInterval(orderLineId);
}

