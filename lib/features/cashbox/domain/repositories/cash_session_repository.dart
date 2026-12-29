import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../entities/cash_session_entity.dart';
import '../params/cash_session_params.dart';

abstract interface class CashSessionRepository {
  Future<Result<CashSessionEntity>> openSession(
    ActingContext actor,
    OpenCashSessionParams params,
  );

  Future<Result<int>> computeExpectedCash(String sessionId);

  Future<Result<CashSessionEntity>> closeSession(
    ActingContext actor,
    CloseCashSessionParams params,
  );

  Future<Result<void>> approveDifference(
    ActingContext actor,
    ApproveCashDifferenceParams params,
  );
}
