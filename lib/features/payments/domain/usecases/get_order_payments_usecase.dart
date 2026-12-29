import '../../../../core/errors/result.dart';
import '../entities/payment_entity.dart';
import '../repositories/payment_repository.dart';

class GetOrderPaymentsUseCase {
  const GetOrderPaymentsUseCase(this._repository);
  final PaymentRepository _repository;

  Future<Result<List<PaymentEntity>>> call(String orderId) =>
      _repository.getOrderPayments(orderId);
}

