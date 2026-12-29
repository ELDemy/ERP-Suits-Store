import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/order_entities.dart';
import '../params/order_params.dart';
import '../repositories/order_repository.dart';

class ReturnRentalLineUseCase {
  const ReturnRentalLineUseCase(this._repository);
  final OrderRepository _repository;

  Future<Result<OrderLineEntity>> call(
    ActingContext actor,
    ReturnRentalLineParams params,
  ) =>
      _repository.returnRentalLine(actor, params);
}
