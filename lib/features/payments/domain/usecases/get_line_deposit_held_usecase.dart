import '../../../../core/errors/result.dart';
import '../repositories/payment_repository.dart';

class GetLineDepositHeldUseCase {
  const GetLineDepositHeldUseCase(this._repository);
  final PaymentRepository _repository;

  Future<Result<int>> call(String orderLineId) =>
      _repository.getLineDepositHeld(orderLineId);
}

