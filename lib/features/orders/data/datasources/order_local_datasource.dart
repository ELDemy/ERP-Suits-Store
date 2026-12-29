import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/order_entities.dart';

final class LineLinkedJobDates {
  const LineLinkedJobDates({
    required this.tailorSendDates,
    required this.preWashSendDates,
    required this.postWashReturnDates,
  });

  final List<String?> tailorSendDates;
  final List<String?> preWashSendDates;
  final List<String?> postWashReturnDates;
}

abstract interface class OrderLocalDataSource {
  Future<OrderEntity> insertOrder(
    OrderEntity order, {
    required ActingContext actor,
    required String now,
  });
  Future<OrderEntity?> findOrderById({
    required String orgId,
    required String orderId,
  });
  Future<void> markOrderCancelled({
    required String orderId,
    required String reason,
    required ActingContext actor,
    required String now,
  });
  Future<void> insertOrderLine(
    OrderLineEntity line, {
    required ActingContext actor,
    required String now,
  });
  Future<OrderLineEntity?> findOrderLineById(String lineId);
  Future<List<OrderLineEntity>> getOrderLines(String orderId);
  Future<List<OrderLineEntity>> getActiveLinesForUnit({
    required String orgId,
    required String physicalUnitId,
  });
  Future<List<OrderLineEntity>> getLeftStoreLines(String orgId);
  Future<void> updateLineDeposit({
    required String orderLineId,
    required int securityDeposit,
    required ActingContext actor,
    required String now,
  });
  Future<OrderLineEntity> markLineHandedOver({
    required String orderLineId,
    required ActingContext actor,
    required String now,
  });
  Future<void> markLineReturned({
    required String orderLineId,
    required int damageFee,
    required ActingContext actor,
    required String now,
  });
  Future<OrderLineEntity> getOrderLineById(String orderLineId);
  Future<void> markLineCancelled({
    required String orderLineId,
    required ActingContext actor,
    required String now,
  });
  Future<void> updateLineBlockingInterval({
    required String orderLineId,
    required String? blockedFrom,
    required String? blockedTo,
  });
  Future<void> insertPieceCheck({
    required String id,
    required String orderLineId,
    required String pieceKey,
    required String pieceLabel,
    required ActingContext actor,
    required String now,
  });
  Future<void> updatePieceCheckReturnState({
    required String orderLineId,
    required String pieceKey,
    required PieceCheckState state,
    required String? note,
    required ActingContext actor,
    required String now,
  });
  Future<LineLinkedJobDates> getLinkedJobDates(String orderLineId);
  Future<PhysicalUnitStatus?> findUnitStatus({
    required String orgId,
    required String unitId,
  });
  Future<void> setUnitStatusWithMovement({
    required String unitId,
    required PhysicalUnitStatus status,
    required StockMovementReason reason,
    required String movementId,
    required String orderLineId,
    String? note,
    required ActingContext actor,
    required String now,
  });
}
