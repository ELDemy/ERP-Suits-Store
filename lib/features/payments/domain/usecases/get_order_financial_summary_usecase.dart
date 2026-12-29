import '../../../../core/errors/result.dart';
import '../entities/payment_entity.dart';
import '../repositories/payment_repository.dart';

class GetOrderFinancialSummaryUseCase {
  const GetOrderFinancialSummaryUseCase(this._repository);
  final PaymentRepository _repository;

  Future<Result<OrderFinancialSummary>> call(String orderId) =>
      _repository.getOrderFinancialSummary(orderId);
}

