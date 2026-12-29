import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/order_entities.dart';
import '../params/order_params.dart';

abstract interface class OrderRepository {
  Future<Result<CreatedOrderResult>> createOrder(
    ActingContext actor,
    CreateOrderParams params,
  );

  Future<Result<OrderLineEntity>> handOverLineAtomic(
    ActingContext actor,
    HandOverLineParams params,
  );

  Future<Result<OrderLineEntity>> returnRentalLine(
    ActingContext actor,
    ReturnRentalLineParams params,
  );

  Future<Result<void>> cancelOrder(
    ActingContext actor,
    CancelOrderParams params,
  );

  Future<Result<void>> recalculateLineBlockingInterval(String orderLineId);

  Future<Result<List<OrderLineEntity>>> getLinesNeedingHandoverReview(
    String orgId,
  );
}
