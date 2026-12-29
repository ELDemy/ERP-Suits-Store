import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/domain/money_rules.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../../payments/data/mappers/payment_mapper.dart';
import '../../domain/entities/cash_session_entity.dart';
import '../daos/cash_session_dao.dart';
import '../mappers/cash_session_mapper.dart';
import 'cash_session_local_datasource.dart';

final class CashSessionLocalDataSourceImpl
    implements CashSessionLocalDataSource {
  const CashSessionLocalDataSourceImpl(this._dao);

  final CashSessionDao _dao;

  @override
  Future<CashSessionEntity?> findOpenForEmployee({
    required String orgId,
    required String branchId,
    required String employeeId,
  }) async =>
      (await _dao.findOpenForEmployee(
        orgId: orgId,
        branchId: branchId,
        employeeId: employeeId,
      ))
          ?.toEntity();

  @override
  Future<CashSessionEntity> insert(
    CashSessionEntity session, {
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.insertSession(session.toInsertCompanion(actor: actor, now: now));
    return (await _dao.getSessionById(session.id)).toEntity();
  }

  @override
  Future<CashSessionEntity?> findById({
    required String orgId,
    required String sessionId,
  }) async =>
      (await _dao.findSessionById(orgId: orgId, sessionId: sessionId))
          ?.toEntity();

  @override
  Future<CashSessionEntity?> findAnyById(String sessionId) async =>
      (await _dao.findAnySessionById(sessionId))?.toEntity();

  @override
  Future<List<PaymentEntry>> getSessionPaymentEntries(String sessionId) async =>
      (await _dao.getSessionPayments(sessionId))
          .map((row) => row.toDomainEntry())
          .toList();

  @override
  Future<CashSessionEntity> close({
    required String sessionId,
    required int expectedCash,
    required int actualCash,
    required int diffAmount,
    String? diffNote,
    required ActingContext actor,
    required String now,
  }) async {
    await _dao.updateSessionById(
      sessionId,
      CashSessionsCompanion(
        closedAt: Value(now),
        expectedCash: Value(expectedCash),
        actualCash: Value(actualCash),
        diffAmount: Value(diffAmount),
        status: Value(CashSessionStatus.closed.dbValue),
        diffNote: Value(diffNote),
        editedAt: Value(now),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      ),
    );
    return (await _dao.getSessionById(sessionId)).toEntity();
  }

  @override
  Future<void> approveDifference({
    required String sessionId,
    String? note,
    required ActingContext actor,
    required String now,
  }) =>
      _dao.updateSessionById(
        sessionId,
        CashSessionsCompanion(
          diffApprovedBy: Value(actor.employeeId),
          diffApprovedAt: Value(now),
          diffNote: Value(note),
          editedAt: Value(now),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );
}

