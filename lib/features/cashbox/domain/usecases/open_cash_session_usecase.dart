import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/cash_session_entity.dart';
import '../params/cash_session_params.dart';
import '../repositories/cash_session_repository.dart';

class OpenCashSessionUseCase {
  const OpenCashSessionUseCase(this._repository);
  final CashSessionRepository _repository;

  Future<Result<CashSessionEntity>> call(
    ActingContext actor,
    OpenCashSessionParams params,
  ) =>
      _repository.openSession(actor, params);
}
