import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/catalog_tables.dart';
import '../../../../core/database/tables/order_tables.dart';
import '../../../../core/domain/erp_enums.dart';

part 'order_dao.g.dart';

@DriftAccessor(
  tables: [
    Orders,
    OrderLines,
    OrderLinePieceChecks,
    PhysicalUnits,
    StockMovements,
    TailoringJobs,
    LaundryJobs,
  ],
)
class OrderDao extends DatabaseAccessor<AppDatabase> with _$OrderDaoMixin {
  OrderDao(super.db);

  Future<void> insertOrder(OrdersCompanion companion) =>
      into(orders).insert(companion);

  Future<Order> getOrderById(String orderId) =>
      (select(orders)..where((t) => t.id.equals(orderId))).getSingle();

  Future<Order?> findOrderById({
    required String orgId,
    required String orderId,
  }) =>
      (select(orders)
            ..where((t) => t.id.equals(orderId) & t.orgId.equals(orgId)))
          .getSingleOrNull();

  Future<void> updateOrderById(String orderId, OrdersCompanion companion) =>
      (update(orders)..where((t) => t.id.equals(orderId))).write(companion);

  Future<void> insertOrderLine(OrderLinesCompanion companion) =>
      into(orderLines).insert(companion);

  Future<OrderLine> getOrderLineById(String lineId) =>
      (select(orderLines)..where((t) => t.id.equals(lineId))).getSingle();

  Future<OrderLine?> findOrderLineById(String lineId) =>
      (select(orderLines)..where((t) => t.id.equals(lineId))).getSingleOrNull();

  Future<List<OrderLine>> getOrderLines(String orderId) =>
      (select(orderLines)..where((t) => t.orderId.equals(orderId))).get();

  Future<void> updateOrderLineById(
    String lineId,
    OrderLinesCompanion companion,
  ) =>
      (update(orderLines)..where((t) => t.id.equals(lineId))).write(companion);

  Future<List<OrderLine>> getActiveLinesForUnit({
    required String orgId,
    required String physicalUnitId,
  }) =>
      (select(orderLines)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.physicalUnitId.equals(physicalUnitId) &
                  t.stage.equals(OrderLineStage.cancelled.dbValue).not(),
            ))
          .get();

  Future<List<OrderLine>> getLeftStoreLines(String orgId) =>
      (select(orderLines)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.stage.isIn([
                    OrderLineStage.handedOver.dbValue,
                    OrderLineStage.returned.dbValue,
                    OrderLineStage.closed.dbValue,
                  ]),
            ))
          .get();

  Future<void> insertPieceCheck(OrderLinePieceChecksCompanion companion) =>
      into(orderLinePieceChecks).insert(companion);

  Future<void> updatePieceCheck({
    required String orderLineId,
    required String pieceKey,
    required OrderLinePieceChecksCompanion companion,
  }) =>
      (update(orderLinePieceChecks)
            ..where(
              (t) =>
                  t.orderLineId.equals(orderLineId) &
                  t.pieceKey.equals(pieceKey),
            ))
          .write(companion);

  Future<List<TailoringJob>> getActiveTailoringJobsForLine(String orderLineId) =>
      (select(tailoringJobs)
            ..where(
              (t) => t.orderLineId.equals(orderLineId) & t.archivedAt.isNull(),
            ))
          .get();

  Future<List<LaundryJob>> getActiveLaundryJobsForLine(String orderLineId) =>
      (select(laundryJobs)
            ..where(
              (t) => t.orderLineId.equals(orderLineId) & t.archivedAt.isNull(),
            ))
          .get();

  Future<PhysicalUnit?> findUnitById({
    required String orgId,
    required String unitId,
  }) =>
      (select(physicalUnits)
            ..where((t) => t.id.equals(unitId) & t.orgId.equals(orgId)))
          .getSingleOrNull();

  Future<void> updateUnitById(String unitId, PhysicalUnitsCompanion companion) =>
      (update(physicalUnits)..where((t) => t.id.equals(unitId)))
          .write(companion);

  Future<void> insertStockMovement(StockMovementsCompanion companion) =>
      into(stockMovements).insert(companion);
}

