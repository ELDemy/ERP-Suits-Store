import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../params/order_params.dart';
import '../repositories/order_repository.dart';

class CancelOrderUseCase {
  const CancelOrderUseCase(this._repository);
  final OrderRepository _repository;

  Future<Result<void>> call(
    ActingContext actor,
    CancelOrderParams params,
  ) =>
      _repository.cancelOrder(actor, params);
}
