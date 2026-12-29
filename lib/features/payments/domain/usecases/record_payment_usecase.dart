import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/payment_entity.dart';
import '../params/payment_params.dart';
import '../repositories/payment_repository.dart';

class RecordPaymentUseCase {
  const RecordPaymentUseCase(this._repository);
  final PaymentRepository _repository;

  Future<Result<PaymentEntity>> call(
    ActingContext actor,
    RecordPaymentParams params,
  ) =>
      _repository.recordPayment(actor, params);
}
