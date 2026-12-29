import '../../../../core/errors/result.dart';
import '../repositories/cash_session_repository.dart';

class ComputeExpectedCashUseCase {
  const ComputeExpectedCashUseCase(this._repository);
  final CashSessionRepository _repository;

  Future<Result<int>> call(String sessionId) =>
      _repository.computeExpectedCash(sessionId);
}

