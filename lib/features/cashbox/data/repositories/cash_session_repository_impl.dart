import '../../../../core/database/transaction_runner.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/domain/money_rules.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/cash_session_entity.dart';
import '../../domain/params/cash_session_params.dart';
import '../../domain/repositories/cash_session_repository.dart';
import '../datasources/cash_session_local_datasource.dart';
import '../mappers/cash_session_mapper.dart';

class CashSessionRepositoryImpl implements CashSessionRepository {
  const CashSessionRepositoryImpl(
    this._transactions,
    this._local,
    this._outbox,
  );

  final TransactionRunner _transactions;
  final CashSessionLocalDataSource _local;
  final OutboxWriter _outbox;

  @override
  Future<Result<CashSessionEntity>> openSession(
    ActingContext actor,
    OpenCashSessionParams params,
  ) =>
      safeCall(() {
        if (params.openingCash < 0) throw ValidationError.invalidAmount;
        final now = actor.nowIso();
        final session = CashSessionEntity(
          id: params.id ?? ActingContext.newId(),
          orgId: actor.orgId,
          branchId: actor.branchId,
          employeeId: actor.employeeId,
          openedAt: now,
          openingCash: params.openingCash,
          status: CashSessionStatus.open,
        );
        return _transactions.run(() async {
          final existing = await _local.findOpenForEmployee(
            orgId: actor.orgId,
            branchId: actor.branchId,
            employeeId: actor.employeeId,
          );
          if (existing != null) {
            throw const InvalidStateError(
              InvalidStateCode.cashSessionAlreadyOpen,
            );
          }
          final saved = await _local.insert(session, actor: actor, now: now);
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.openCashSession,
            writes: [SyncEntity.cashSession.key(saved.id)],
            payload: saved.toOpenPayload(editedAt: now),
          );
          return saved;
        });
      });

  @override
  Future<Result<int>> computeExpectedCash(String sessionId) =>
      safeCall(() => _computeExpectedCashRaw(sessionId));

  Future<int> _computeExpectedCashRaw(String sessionId) async {
    final session = await _local.findAnyById(sessionId);
    if (session == null) {
      throw NotFoundError(entity: AppEntityType.cashSession, id: sessionId);
    }
    final entries = await _local.getSessionPaymentEntries(sessionId);
    return calculateCashSessionExpected(
      openingCash: session.openingCash,
      sessionPayments: entries,
    );
  }

  @override
  Future<Result<CashSessionEntity>> closeSession(
    ActingContext actor,
    CloseCashSessionParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        return _transactions.run(() async {
          final session = await _local.findById(
            orgId: actor.orgId,
            sessionId: params.sessionId,
          );
          if (session == null) {
            throw NotFoundError(
              entity: AppEntityType.cashSession,
              id: params.sessionId,
            );
          }
          if (session.status != CashSessionStatus.open) {
            throw const InvalidStateError(
              InvalidStateCode.cashSessionAlreadyClosed,
            );
          }
          final expected = await _computeExpectedCashRaw(params.sessionId);
          final diff = params.actualCash - expected;
          final closed = await _local.close(
            sessionId: params.sessionId,
            expectedCash: expected,
            actualCash: params.actualCash,
            diffAmount: diff,
            diffNote: params.diffNote,
            actor: actor,
            now: now,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.closeCashSession,
            writes: [SyncEntity.cashSession.key(params.sessionId)],
            payload: {
              SyncPayloadKeys.id: params.sessionId,
              SyncPayloadKeys.closedAt: now,
              SyncPayloadKeys.expectedCash: expected,
              SyncPayloadKeys.actualCash: params.actualCash,
              SyncPayloadKeys.diffAmount: diff,
              SyncPayloadKeys.status: CashSessionStatus.closed.dbValue,
              SyncPayloadKeys.diffNote: params.diffNote,
              SyncPayloadKeys.editedAt: now,
              SyncPayloadKeys.updatedBy: actor.employeeId,
            },
          );
          return closed;
        });
      });

  @override
  Future<Result<void>> approveDifference(
    ActingContext actor,
    ApproveCashDifferenceParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        return _transactions.run(() async {
          final session = await _local.findById(
            orgId: actor.orgId,
            sessionId: params.sessionId,
          );
          if (session == null) {
            throw NotFoundError(
              entity: AppEntityType.cashSession,
              id: params.sessionId,
            );
          }
          final note = params.note ?? session.diffNote;
          await _local.approveDifference(
            sessionId: params.sessionId,
            note: note,
            actor: actor,
            now: now,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.approveCashDifference,
            writes: [SyncEntity.cashSession.key(params.sessionId)],
            payload: {
              SyncPayloadKeys.id: params.sessionId,
              SyncPayloadKeys.diffApprovedBy: actor.employeeId,
              SyncPayloadKeys.diffApprovedAt: now,
              SyncPayloadKeys.diffNote: note,
              SyncPayloadKeys.editedAt: now,
            },
          );
        });
      });
}
