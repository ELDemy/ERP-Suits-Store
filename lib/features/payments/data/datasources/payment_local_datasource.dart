import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/payment_entity.dart';

/// Lightweight projection returned by [PaymentLocalDataSource] for balance math.
final class OrderTotalsSnapshot {
  const OrderTotalsSnapshot({
    required this.totalAmount,
    required this.lineDamageFees,
  });

  final int totalAmount;
  final List<int> lineDamageFees;
}

abstract interface class PaymentLocalDataSource {
  Future<PaymentEntity> insert(
    PaymentEntity payment, {
    required ActingContext actor,
  });
  Future<List<PaymentEntity>> getOrderPayments(String orderId);
  Future<OrderTotalsSnapshot?> getOrderTotalsSnapshot(String orderId);
  Future<String?> findOrderIdForLine(String orderLineId);
}
