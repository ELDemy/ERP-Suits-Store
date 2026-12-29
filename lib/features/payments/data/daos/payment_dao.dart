import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/finance_and_local_tables.dart';
import '../../../../core/database/tables/order_tables.dart';
import '../../../../core/domain/erp_enums.dart';

part 'payment_dao.g.dart';

@DriftAccessor(tables: [Payments, Orders, OrderLines])
class PaymentDao extends DatabaseAccessor<AppDatabase> with _$PaymentDaoMixin {
  PaymentDao(super.db);

  Future<void> insertPayment(PaymentsCompanion companion) =>
      into(payments).insert(companion);

  Future<Payment> getPaymentById(String id) =>
      (select(payments)..where((t) => t.id.equals(id))).getSingle();

  Future<List<Payment>> getOrderPayments(String orderId) => (select(payments)
        ..where((t) => t.orderId.equals(orderId) & t.archivedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
      .get();

  Future<Order?> findOrderById(String orderId) =>
      (select(orders)..where((t) => t.id.equals(orderId))).getSingleOrNull();

  Future<List<OrderLine>> getActiveOrderLines(String orderId) =>
      (select(orderLines)
            ..where(
              (t) =>
                  t.orderId.equals(orderId) &
                  t.stage.equals(OrderLineStage.cancelled.dbValue).not(),
            ))
          .get();

  Future<OrderLine?> findOrderLineById(String orderLineId) =>
      (select(orderLines)..where((t) => t.id.equals(orderLineId)))
          .getSingleOrNull();
}

