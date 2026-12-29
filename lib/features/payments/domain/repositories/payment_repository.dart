import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/payment_entity.dart';
import '../params/payment_params.dart';

abstract interface class PaymentRepository {
  Future<Result<PaymentEntity>> recordPayment(
    ActingContext actor,
    RecordPaymentParams params,
  );

  Future<Result<List<PaymentEntity>>> getOrderPayments(String orderId);

  Future<Result<OrderFinancialSummary>> getOrderFinancialSummary(
    String orderId,
  );

  Future<Result<int>> getLineDepositHeld(String orderLineId);
}
