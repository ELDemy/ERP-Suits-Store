import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/finance_and_local_tables.dart';
import '../../../../core/domain/erp_enums.dart';

part 'cash_session_dao.g.dart';

@DriftAccessor(tables: [CashSessions, Payments])
class CashSessionDao extends DatabaseAccessor<AppDatabase>
    with _$CashSessionDaoMixin {
  CashSessionDao(super.db);

  Future<CashSession?> findOpenForEmployee({
    required String orgId,
    required String branchId,
    required String employeeId,
  }) =>
      (select(cashSessions)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.branchId.equals(branchId) &
                  t.employeeId.equals(employeeId) &
                  t.status.equals(CashSessionStatus.open.dbValue),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<void> insertSession(CashSessionsCompanion companion) =>
      into(cashSessions).insert(companion);

  Future<CashSession> getSessionById(String sessionId) =>
      (select(cashSessions)..where((t) => t.id.equals(sessionId))).getSingle();

  Future<CashSession?> findSessionById({
    required String orgId,
    required String sessionId,
  }) =>
      (select(cashSessions)
            ..where((t) => t.id.equals(sessionId) & t.orgId.equals(orgId)))
          .getSingleOrNull();

  Future<CashSession?> findAnySessionById(String sessionId) =>
      (select(cashSessions)..where((t) => t.id.equals(sessionId)))
          .getSingleOrNull();

  Future<void> updateSessionById(
    String sessionId,
    CashSessionsCompanion companion,
  ) =>
      (update(cashSessions)..where((t) => t.id.equals(sessionId)))
          .write(companion);

  Future<List<Payment>> getSessionPayments(String sessionId) =>
      (select(payments)
            ..where(
              (t) => t.cashSessionId.equals(sessionId) & t.archivedAt.isNull(),
            ))
          .get();
}

