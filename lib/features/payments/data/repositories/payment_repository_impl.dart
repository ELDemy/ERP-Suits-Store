import '../../../../core/database/transaction_runner.dart';
import '../../../../core/domain/money_rules.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/params/payment_params.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_local_datasource.dart';
import '../mappers/payment_mapper.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl(
    this._transactions,
    this._local,
    this._outbox,
  );

  final TransactionRunner _transactions;
  final PaymentLocalDataSource _local;
  final OutboxWriter _outbox;

  @override
  Future<Result<PaymentEntity>> recordPayment(
    ActingContext actor,
    RecordPaymentParams params,
  ) =>
      safeCall(() {
        if (params.amount <= 0) throw ValidationError.invalidAmount;
        if (params.kind.requiresOrderLine && params.orderLineId == null) {
          throw ValidationError.requiredField;
        }
        if (params.isReversal && params.reversesPaymentId == null) {
          throw ValidationError.requiredField;
        }
        final now = actor.nowIso();
        final payment = PaymentEntity(
          id: params.id ?? ActingContext.newId(),
          orgId: actor.orgId,
          branchId: actor.branchId,
          orderId: params.orderId,
          orderLineId: params.orderLineId,
          cashSessionId: params.cashSessionId,
          kind: params.kind,
          method: params.method,
          amount: params.amount,
          isReversal: params.isReversal,
          reversesPaymentId: params.reversesPaymentId,
          reference: params.reference,
          note: params.note,
          recordedAt: now,
        );

        return _transactions.run(() async {
          final saved = await _local.insert(payment, actor: actor);
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.recordPayment,
            writes: [SyncEntity.payment.key(saved.id)],
            needs: [
              SyncEntity.order.key(params.orderId),
              if (params.orderLineId != null)
                SyncEntity.orderLine.key(params.orderLineId!),
              if (params.cashSessionId != null)
                SyncEntity.cashSession.key(params.cashSessionId!),
              if (params.reversesPaymentId != null)
                SyncEntity.payment.key(params.reversesPaymentId!),
            ],
            payload: saved.toSyncPayload(createdBy: actor.employeeId),
          );
          return saved;
        });
      });

  @override
  Future<Result<List<PaymentEntity>>> getOrderPayments(String orderId) =>
      safeCall(() => _local.getOrderPayments(orderId));

  @override
  Future<Result<OrderFinancialSummary>> getOrderFinancialSummary(
    String orderId,
  ) =>
      safeCall(() async {
        final snapshot = await _local.getOrderTotalsSnapshot(orderId);
        if (snapshot == null) {
          throw NotFoundError(entity: AppEntityType.order, id: orderId);
        }
        final payments = await _local.getOrderPayments(orderId);
        final entries = payments.map((p) => p.toDomainEntry()).toList();
        final damageFees =
            snapshot.lineDamageFees.fold<int>(0, (sum, fee) => sum + fee);
        final mustPay = calculateOrderMustPay(
          orderTotalAmount: snapshot.totalAmount,
          lineDamageFees: snapshot.lineDamageFees,
        );
        final paid = calculateOrderPaid(entries);
        return OrderFinancialSummary(
          totalAmount: snapshot.totalAmount,
          damageFees: damageFees,
          mustPay: mustPay,
          paid: paid,
          balance: mustPay - paid,
          payments: payments,
        );
      });

  @override
  Future<Result<int>> getLineDepositHeld(String orderLineId) =>
      safeCall(() async {
        final orderId = await _local.findOrderIdForLine(orderLineId);
        if (orderId == null) {
          throw NotFoundError(
            entity: AppEntityType.orderLine,
            id: orderLineId,
          );
        }
        final payments = await _local.getOrderPayments(orderId);
        return calculateLineDepositHeld(
          orderLineId: orderLineId,
          payments: payments.map((p) => p.toDomainEntry()),
        );
      });
}
