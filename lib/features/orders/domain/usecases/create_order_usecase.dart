import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/order_entities.dart';
import '../params/order_params.dart';
import '../repositories/order_repository.dart';

class CreateOrderUseCase {
  const CreateOrderUseCase(this._repository);
  final OrderRepository _repository;

  Future<Result<CreatedOrderResult>> call(
    ActingContext actor,
    CreateOrderParams params,
  ) =>
      _repository.createOrder(actor, params);
}
