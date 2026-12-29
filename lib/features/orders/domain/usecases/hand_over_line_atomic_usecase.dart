import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/order_entities.dart';
import '../params/order_params.dart';
import '../repositories/order_repository.dart';

class HandOverLineAtomicUseCase {
  const HandOverLineAtomicUseCase(this._repository);
  final OrderRepository _repository;

  Future<Result<OrderLineEntity>> call(
    ActingContext actor,
    HandOverLineParams params,
  ) =>
      _repository.handOverLineAtomic(actor, params);
}
