import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../params/cash_session_params.dart';
import '../repositories/cash_session_repository.dart';

class ApproveCashDifferenceUseCase {
  const ApproveCashDifferenceUseCase(this._repository);
  final CashSessionRepository _repository;

  Future<Result<void>> call(
    ActingContext actor,
    ApproveCashDifferenceParams params,
  ) =>
      _repository.approveDifference(actor, params);
}
