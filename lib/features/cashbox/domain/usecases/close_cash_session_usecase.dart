import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/cash_session_entity.dart';
import '../params/cash_session_params.dart';
import '../repositories/cash_session_repository.dart';

class CloseCashSessionUseCase {
  const CloseCashSessionUseCase(this._repository);
  final CashSessionRepository _repository;

  Future<Result<CashSessionEntity>> call(
    ActingContext actor,
    CloseCashSessionParams params,
  ) =>
      _repository.closeSession(actor, params);
}
