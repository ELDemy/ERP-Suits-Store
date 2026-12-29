import '../../../../core/domain/money_rules.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/cash_session_entity.dart';

abstract interface class CashSessionLocalDataSource {
  Future<CashSessionEntity?> findOpenForEmployee({
    required String orgId,
    required String branchId,
    required String employeeId,
  });
  Future<CashSessionEntity> insert(
    CashSessionEntity session, {
    required ActingContext actor,
    required String now,
  });
  Future<CashSessionEntity?> findById({
    required String orgId,
    required String sessionId,
  });
  Future<CashSessionEntity?> findAnyById(String sessionId);
  Future<List<PaymentEntry>> getSessionPaymentEntries(String sessionId);
  Future<CashSessionEntity> close({
    required String sessionId,
    required int expectedCash,
    required int actualCash,
    required int diffAmount,
    String? diffNote,
    required ActingContext actor,
    required String now,
  });
  Future<void> approveDifference({
    required String sessionId,
    String? note,
    required ActingContext actor,
    required String now,
  });
}
