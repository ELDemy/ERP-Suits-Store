import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/payment_entity.dart';
import '../daos/payment_dao.dart';
import '../mappers/payment_mapper.dart';
import 'payment_local_datasource.dart';

final class PaymentLocalDataSourceImpl implements PaymentLocalDataSource {
  const PaymentLocalDataSourceImpl(this._dao);

  final PaymentDao _dao;

  @override
  Future<PaymentEntity> insert(
    PaymentEntity payment, {
    required ActingContext actor,
  }) async {
    await _dao.insertPayment(payment.toInsertCompanion(actor));
    return (await _dao.getPaymentById(payment.id)).toEntity();
  }

  @override
  Future<List<PaymentEntity>> getOrderPayments(String orderId) async =>
      (await _dao.getOrderPayments(orderId))
          .map((row) => row.toEntity())
          .toList();

  @override
  Future<OrderTotalsSnapshot?> getOrderTotalsSnapshot(String orderId) async {
    final order = await _dao.findOrderById(orderId);
    if (order == null) return null;
    final lines = await _dao.getActiveOrderLines(orderId);
    return OrderTotalsSnapshot(
      totalAmount: order.totalAmount,
      lineDamageFees: lines.map((l) => l.damageFee).toList(),
    );
  }

  @override
  Future<String?> findOrderIdForLine(String orderLineId) async =>
      (await _dao.findOrderLineById(orderLineId))?.orderId;
}

