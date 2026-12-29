import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/order_entities.dart';
import '../daos/order_dao.dart';
import '../mappers/order_mapper.dart';
import 'order_local_datasource.dart';

final class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  const OrderLocalDataSourceImpl(this._dao);

  final OrderDao _dao;

  @override
  Future<OrderEntity> insertOrder(
    OrderEntity order, {
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.insertOrder(order.toInsertCompanion(actor: actor, now: now));
    return (await _dao.getOrderById(order.id)).toEntity();
  }

  @override
  Future<OrderEntity?> findOrderById({
    required String orgId,
    required String orderId,
  }) async =>
      (await _dao.findOrderById(orgId: orgId, orderId: orderId))?.toEntity();

  @override
  Future<void> markOrderCancelled({
    required String orderId,
    required String reason,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateOrderById(
        orderId,
        OrdersCompanion(
          status: Value(OrderStatus.cancelled.dbValue),
          cancelledAt: Value(now),
          cancelledBy: Value(actor.employeeId),
          cancelReason: Value(reason),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<void> insertOrderLine(
    OrderLineEntity line, {
    required ActingContext actor,
    required String now,
  }) =>
      _dao.insertOrderLine(line.toInsertCompanion(actor: actor, now: now));

  @override
  Future<OrderLineEntity?> findOrderLineById(String lineId) async =>
      (await _dao.findOrderLineById(lineId))?.toEntity();

  @override
  Future<OrderLineEntity> getOrderLineById(String orderLineId) async =>
      (await _dao.getOrderLineById(orderLineId)).toEntity();

  @override
  Future<List<OrderLineEntity>> getOrderLines(String orderId) async =>
      (await _dao.getOrderLines(orderId)).map((row) => row.toEntity()).toList();

  @override
  Future<List<OrderLineEntity>> getActiveLinesForUnit({
    required String orgId,
    required String physicalUnitId,
  }) async =>
      (await _dao.getActiveLinesForUnit(
        orgId: orgId,
        physicalUnitId: physicalUnitId,
      ))
          .map((row) => row.toEntity())
          .toList();

  @override
  Future<List<OrderLineEntity>> getLeftStoreLines(String orgId) async =>
      (await _dao.getLeftStoreLines(orgId))
          .map((row) => row.toEntity())
          .toList();

  @override
  Future<void> updateLineDeposit({
    required String orderLineId,
    required int securityDeposit,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateOrderLineById(
        orderLineId,
        OrderLinesCompanion(
          securityDeposit: Value(securityDeposit),
          depositChangedBy: Value(actor.employeeId),
          depositChangedAt: Value(now),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<OrderLineEntity> markLineHandedOver({
    required String orderLineId,
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.updateOrderLineById(
      orderLineId,
      OrderLinesCompanion(
        stage: Value(OrderLineStage.handedOver.dbValue),
        handoverDoneAt: Value(now),
        handoverBy: Value(actor.employeeId),
        editedAt: Value(now),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      ),
    );
    return (await _dao.getOrderLineById(orderLineId)).toEntity();
  }

  @override
  Future<void> markLineReturned({
    required String orderLineId,
    required int damageFee,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateOrderLineById(
        orderLineId,
        OrderLinesCompanion(
          stage: Value(OrderLineStage.returned.dbValue),
          damageFee: Value(damageFee),
          returnDoneAt: Value(now),
          returnBy: Value(actor.employeeId),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<void> markLineCancelled({
    required String orderLineId,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateOrderLineById(
        orderLineId,
        OrderLinesCompanion(
          stage: Value(OrderLineStage.cancelled.dbValue),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<void> updateLineBlockingInterval({
    required String orderLineId,
    required String? blockedFrom,
    required String? blockedTo,
  }) =>
      _dao.updateOrderLineById(
        orderLineId,
        OrderLinesCompanion(
          blockedFrom: Value(blockedFrom),
          blockedTo: Value(blockedTo),
        ),
      );

  @override
  Future<void> insertPieceCheck({
    required String id,
    required String orderLineId,
    required String pieceKey,
    required String pieceLabel,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.insertPieceCheck(
        OrderLinePieceChecksCompanion.insert(
          id: id,
          orgId: actor.orgId,
          branchId: actor.branchId,
          orderLineId: orderLineId,
          pieceKey: pieceKey,
          pieceLabel: pieceLabel,
          createdAt: now,
          editedAt: now,
          createdBy: Value(actor.employeeId),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<void> updatePieceCheckReturnState({
    required String orderLineId,
    required String pieceKey,
    required PieceCheckState state,
    required String? note,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updatePieceCheck(
        orderLineId: orderLineId,
        pieceKey: pieceKey,
        companion: OrderLinePieceChecksCompanion(
          returnState: Value(state.dbValue),
          note: Value(note),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<LineLinkedJobDates> getLinkedJobDates(String orderLineId) async {
    final tailoring = await _dao.getActiveTailoringJobsForLine(orderLineId);
    final laundry = await _dao.getActiveLaundryJobsForLine(orderLineId);
    return LineLinkedJobDates(
      tailorSendDates: tailoring.map((j) => j.sendDate).toList(),
      preWashSendDates: laundry
          .where((j) => j.phase == LaundryPhase.prePickup.dbValue)
          .map((j) => j.sendDate)
          .toList(),
      postWashReturnDates: laundry
          .where((j) => j.phase == LaundryPhase.postReturn.dbValue)
          .map((j) => j.returnDoneAt?.substring(0, 10) ?? j.expectedReturnDate)
          .toList(),
    );
  }

  @override
  Future<PhysicalUnitStatus?> findUnitStatus({
    required String orgId,
    required String unitId,
  }) async {
    final unit = await _dao.findUnitById(orgId: orgId, unitId: unitId);
    return unit == null ? null : PhysicalUnitStatus.fromDb(unit.status);
  }

  @override
  Future<void> setUnitStatusWithMovement({
    required String unitId,
    required PhysicalUnitStatus status,
    required StockMovementReason reason,
    required String movementId,
    required String orderLineId,
    String? note,
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.updateUnitById(
      unitId,
      PhysicalUnitsCompanion(
        status: Value(status.dbValue),
        editedAt: Value(now),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      ),
    );
    await _dao.insertStockMovement(
      StockMovementsCompanion.insert(
        id: movementId,
        orgId: actor.orgId,
        branchId: actor.branchId,
        physicalUnitId: unitId,
        reason: reason.dbValue,
        orderLineId: Value(orderLineId),
        note: Value(note),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      ),
    );
  }
}

