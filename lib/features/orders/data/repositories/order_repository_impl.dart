import '../../../../core/database/transaction_runner.dart';
import '../../../../core/domain/availability_rules.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/domain/money_rules.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/sync/local_sequence_service.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../../payments/domain/params/payment_params.dart';
import '../../../payments/domain/repositories/payment_repository.dart';
import '../../domain/entities/order_entities.dart';
import '../../domain/params/order_params.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_local_datasource.dart';
import '../mappers/order_mapper.dart';

class OrderRepositoryImpl implements OrderRepository {
  const OrderRepositoryImpl(
    this._transactions,
    this._local,
    this._outbox,
    this._sequences,
    this._payments,
  );

  final TransactionRunner _transactions;
  final OrderLocalDataSource _local;
  final OutboxWriter _outbox;
  final LocalSequenceService _sequences;
  final PaymentRepository _payments;

  @override
  Future<Result<CreatedOrderResult>> createOrder(
    ActingContext actor,
    CreateOrderParams params,
  ) =>
      safeCall(() {
        if (params.lines.isEmpty) throw ValidationError.invalidInput;
        for (final line in params.lines) {
          if (params.orderType != OrderType.service &&
              line.physicalUnitId == null) {
            throw ValidationError.requiredField;
          }
        }
        final now = actor.nowIso();
        final today = toDateOnly(actor.nowUtc());
        final orderId = params.orderId ?? ActingContext.newId();
        final subtotal = params.lines.fold<int>(0, (s, l) => s + l.unitPrice);
        final discountAmount = calculateDiscountAmount(
          subtotal: subtotal,
          discountType: params.discountType,
          discountValue: params.discountValue,
        );
        final totalAmount = calculateOrderTotal(
          subtotal: subtotal,
          discountAmount: discountAmount,
        );

        return _transactions.run(() async {
          final invoiceNumber = await _sequences.nextInvoiceNumber(
            orgId: actor.orgId,
            branchNum: params.branchNum,
          );
          final order = await _local.insertOrder(
            OrderEntity(
              id: orderId,
              orgId: actor.orgId,
              branchId: actor.branchId,
              customerId: params.customerId,
              orderType: params.orderType,
              invoiceNumber: invoiceNumber,
              paperInvoiceRef: params.paperInvoiceRef,
              subtotal: subtotal,
              discountType: params.discountType,
              discountValue: params.discountValue,
              discountAmount: discountAmount,
              discountReason: params.discountReason,
              totalAmount: totalAmount,
              status: OrderStatus.active,
              notes: params.notes,
            ),
            actor: actor,
            now: now,
          );

          final createdLineIds = <String>[];
          final writeKeys = <String>[SyncEntity.order.key(orderId)];
          final needKeys = <String>[SyncEntity.customer.key(params.customerId)];

          for (final input in params.lines) {
            final lineId = input.id ?? ActingContext.newId();
            final fromDate = params.orderType == OrderType.rental
                ? computeBlockedFrom(handoverDate: input.handoverDate)
                : null;
            final toDate = params.orderType == OrderType.rental
                ? computeBlockedTo(returnDueDate: input.returnDueDate)
                : null;

            if (params.orderType == OrderType.rental &&
                input.physicalUnitId != null &&
                fromDate != null &&
                toDate != null) {
              await _assertNoRentalOverlap(
                orgId: actor.orgId,
                physicalUnitId: input.physicalUnitId!,
                from: fromDate,
                to: toDate,
                today: today,
              );
            }
            if (params.orderType == OrderType.sale &&
                input.physicalUnitId != null) {
              await _markUnitSold(
                actor: actor,
                physicalUnitId: input.physicalUnitId!,
                orderLineId: lineId,
                now: now,
                writeKeys: writeKeys,
              );
            }

            await _local.insertOrderLine(
              OrderLineEntity(
                id: lineId,
                orgId: actor.orgId,
                branchId: actor.branchId,
                orderId: orderId,
                physicalUnitId: input.physicalUnitId,
                serviceDescription: input.serviceDescription,
                unitPrice: input.unitPrice,
                securityDeposit: input.securityDeposit,
                damageFee: 0,
                stage: OrderLineStage.booked,
                fittingDate: input.fittingDate == null
                    ? null
                    : formatIsoDate(input.fittingDate!),
                fittingTime: input.fittingTime,
                handoverDate: input.handoverDate == null
                    ? null
                    : formatIsoDate(input.handoverDate!),
                handoverTime: input.handoverTime,
                returnDueDate: input.returnDueDate == null
                    ? null
                    : formatIsoDate(input.returnDueDate!),
                returnDueTime: input.returnDueTime,
                blockedFrom: fromDate == null ? null : formatIsoDate(fromDate),
                blockedTo: toDate == null ? null : formatIsoDate(toDate),
                notes: input.notes,
              ),
              actor: actor,
              now: now,
            );
            createdLineIds.add(lineId);
            writeKeys.add(SyncEntity.orderLine.key(lineId));
            if (input.physicalUnitId != null) {
              needKeys.add(SyncEntity.unit.key(input.physicalUnitId!));
            }
            for (final (key, label) in input.pieceChecklist) {
              final checkId = ActingContext.newId();
              await _local.insertPieceCheck(
                id: checkId,
                orderLineId: lineId,
                pieceKey: key,
                pieceLabel: label,
                actor: actor,
                now: now,
              );
              writeKeys.add(SyncEntity.pieceCheck.key(checkId));
            }
          }

          if (params.initialAdvanceAmount != null &&
              params.initialAdvanceAmount! > 0) {
            final res = await _payments.recordPayment(
              actor,
              RecordPaymentParams(
                orderId: orderId,
                kind: PaymentKind.advance,
                method: params.initialAdvanceMethod,
                amount: params.initialAdvanceAmount!,
                cashSessionId: params.cashSessionId,
              ),
            );
            switch (res) {
              case Success(:final data):
                writeKeys.add(SyncEntity.payment.key(data.id));
              case Failure(:final error):
                throw error;
            }
          }

          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.createOrder,
            writes: writeKeys,
            needs: needKeys,
            payload: order.toCreatePayload(
              lineIds: createdLineIds,
              createdAt: now,
            ),
          );
          final savedLines = await _local.getOrderLines(orderId);
          return CreatedOrderResult(order: order, lines: savedLines);
        });
      });

  @override
  Future<Result<OrderLineEntity>> handOverLineAtomic(
    ActingContext actor,
    HandOverLineParams params,
  ) =>
      safeCall(() {
        if (params.overrideSecurityDeposit != null &&
            params.overrideSecurityDeposit! < 0) {
          throw ValidationError.invalidAmount;
        }
        final now = actor.nowIso();
        return _transactions.run(() async {
          final line = await _local.findOrderLineById(params.orderLineId);
          if (line == null) {
            throw NotFoundError(
              entity: AppEntityType.orderLine,
              id: params.orderLineId,
            );
          }
          if (line.stage != OrderLineStage.booked) {
            throw const InvalidStateError(InvalidStateCode.lineNotBooked);
          }
          var requiredDeposit = line.securityDeposit;
          if (params.overrideSecurityDeposit != null &&
              params.overrideSecurityDeposit != line.securityDeposit) {
            requiredDeposit = params.overrideSecurityDeposit!;
            await _local.updateLineDeposit(
              orderLineId: params.orderLineId,
              securityDeposit: requiredDeposit,
              actor: actor,
              now: now,
            );
          }
          if (params.collectBalanceAmount != null &&
              params.collectBalanceAmount! > 0) {
            final res = await _payments.recordPayment(
              actor,
              RecordPaymentParams(
                orderId: line.orderId,
                kind: PaymentKind.payment,
                method: params.balanceMethod,
                amount: params.collectBalanceAmount!,
                cashSessionId: params.cashSessionId,
              ),
            );
            if (res case Failure(:final error)) throw error;
          }
          if (params.collectDepositAmount != null &&
              params.collectDepositAmount! > 0) {
            final res = await _payments.recordPayment(
              actor,
              RecordPaymentParams(
                orderId: line.orderId,
                orderLineId: params.orderLineId,
                kind: PaymentKind.depositIn,
                method: params.depositMethod,
                amount: params.collectDepositAmount!,
                cashSessionId: params.cashSessionId,
              ),
            );
            if (res case Failure(:final error)) throw error;
          }

          final summaryRes =
              await _payments.getOrderFinancialSummary(line.orderId);
          final summary = switch (summaryRes) {
            Success(:final data) => data,
            Failure(:final error) => throw error,
          };
          final heldRes = await _payments.getLineDepositHeld(params.orderLineId);
          final depositHeld = switch (heldRes) {
            Success(:final data) => data,
            Failure(:final error) => throw error,
          };
          if (!canHandOverLine(
            orderBalance: summary.balance,
            lineSecurityDeposit: requiredDeposit,
            lineDepositHeld: depositHeld,
          )) {
            throw HandoverGateError(
              orderId: line.orderId,
              orderLineId: params.orderLineId,
              orderBalance: summary.balance,
              securityDeposit: requiredDeposit,
              depositHeld: depositHeld,
            );
          }
          final updated = await _local.markLineHandedOver(
            orderLineId: params.orderLineId,
            actor: actor,
            now: now,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.handOverOrderLine,
            writes: [SyncEntity.orderLine.key(params.orderLineId)],
            needs: [SyncEntity.order.key(line.orderId)],
            payload: {
              SyncPayloadKeys.orderLineId: params.orderLineId,
              SyncPayloadKeys.orderId: line.orderId,
              SyncPayloadKeys.securityDeposit: requiredDeposit,
              SyncPayloadKeys.handoverDoneAt: now,
              SyncPayloadKeys.handoverBy: actor.employeeId,
              SyncPayloadKeys.editedAt: now,
            },
          );
          return updated;
        });
      });

  @override
  Future<Result<OrderLineEntity>> returnRentalLine(
    ActingContext actor,
    ReturnRentalLineParams params,
  ) =>
      safeCall(() {
        if (params.damageFee < 0) throw ValidationError.invalidAmount;
        final now = actor.nowIso();
        return _transactions.run(() async {
          final line = await _local.findOrderLineById(params.orderLineId);
          if (line == null) {
            throw NotFoundError(
              entity: AppEntityType.orderLine,
              id: params.orderLineId,
            );
          }
          if (line.stage != OrderLineStage.handedOver) {
            throw const InvalidStateError(InvalidStateCode.lineNotHandedOver);
          }
          for (final entry in params.pieceStates.entries) {
            await _local.updatePieceCheckReturnState(
              orderLineId: params.orderLineId,
              pieceKey: entry.key,
              state: entry.value.$1,
              note: entry.value.$2,
              actor: actor,
              now: now,
            );
          }
          await _local.markLineReturned(
            orderLineId: params.orderLineId,
            damageFee: params.damageFee,
            actor: actor,
            now: now,
          );
          await _recalculateRaw(params.orderLineId);
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.returnOrderLine,
            writes: [SyncEntity.orderLine.key(params.orderLineId)],
            needs: [SyncEntity.order.key(line.orderId)],
            payload: {
              SyncPayloadKeys.orderLineId: params.orderLineId,
              SyncPayloadKeys.damageFee: params.damageFee,
              SyncPayloadKeys.returnDoneAt: now,
              SyncPayloadKeys.returnBy: actor.employeeId,
              SyncPayloadKeys.editedAt: now,
            },
          );
          return _local.getOrderLineById(params.orderLineId);
        });
      });

  @override
  Future<Result<void>> cancelOrder(
    ActingContext actor,
    CancelOrderParams params,
  ) =>
      safeCall(() {
        final trimmedReason = params.reason.trim();
        if (trimmedReason.isEmpty) throw ValidationError.requiredField;
        final now = actor.nowIso();
        return _transactions.run(() async {
          final order = await _local.findOrderById(
            orgId: actor.orgId,
            orderId: params.orderId,
          );
          if (order == null) {
            throw NotFoundError(entity: AppEntityType.order, id: params.orderId);
          }
          final lines = await _local.getOrderLines(params.orderId);
          final hasHandedOver = lines.any(
            (l) =>
                l.stage == OrderLineStage.handedOver ||
                l.stage == OrderLineStage.returned ||
                l.stage == OrderLineStage.closed,
          );
          if (hasHandedOver) {
            throw const InvalidStateError(
              InvalidStateCode.orderAlreadyHandedOver,
            );
          }
          final writeKeys = <String>[SyncEntity.order.key(params.orderId)];
          await _local.markOrderCancelled(
            orderId: params.orderId,
            reason: trimmedReason,
            actor: actor,
            now: now,
          );
          for (final line in lines) {
            await _local.markLineCancelled(
              orderLineId: line.id,
              actor: actor,
              now: now,
            );
            writeKeys.add(SyncEntity.orderLine.key(line.id));
            if (order.orderType == OrderType.sale &&
                line.physicalUnitId != null) {
              final movementId = ActingContext.newId();
              await _local.setUnitStatusWithMovement(
                unitId: line.physicalUnitId!,
                status: PhysicalUnitStatus.available,
                reason: StockMovementReason.saleCancelRestore,
                movementId: movementId,
                orderLineId: line.id,
                note: trimmedReason,
                actor: actor,
                now: now,
              );
              writeKeys.add(SyncEntity.unit.key(line.physicalUnitId!));
              writeKeys.add(SyncEntity.stockMovement.key(movementId));
            }
          }
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.cancelOrder,
            writes: writeKeys,
            payload: {
              SyncPayloadKeys.orderId: params.orderId,
              SyncPayloadKeys.cancelReason: trimmedReason,
              SyncPayloadKeys.cancelledAt: now,
              SyncPayloadKeys.cancelledBy: actor.employeeId,
              SyncPayloadKeys.editedAt: now,
            },
          );
        });
      });

  @override
  Future<Result<void>> recalculateLineBlockingInterval(String orderLineId) =>
      safeCall(() => _recalculateRaw(orderLineId));

  Future<void> _recalculateRaw(String orderLineId) async {
    final line = await _local.findOrderLineById(orderLineId);
    if (line == null) return;
    final linked = await _local.getLinkedJobDates(orderLineId);
    DateTime? earliest(Iterable<String?> dates) {
      DateTime? best;
      for (final raw in dates) {
        if (raw == null) continue;
        final d = parseIsoDate(raw);
        if (best == null || d.isBefore(best)) best = d;
      }
      return best;
    }

    DateTime? latest(Iterable<String?> dates) {
      DateTime? best;
      for (final raw in dates) {
        if (raw == null) continue;
        final d = parseIsoDate(raw);
        if (best == null || d.isAfter(best)) best = d;
      }
      return best;
    }

    final blockedFrom = computeBlockedFrom(
      tailorSendDate: earliest(linked.tailorSendDates),
      preWashSendDate: earliest(linked.preWashSendDates),
      handoverDate: line.handoverDate == null
          ? null
          : parseIsoDate(line.handoverDate!),
    );
    final blockedTo = computeBlockedTo(
      postReturnWashReturnDate: latest(linked.postWashReturnDates),
      actualReturnDate: line.returnDoneAt == null
          ? null
          : parseIsoDate(line.returnDoneAt!.substring(0, 10)),
      returnDueDate: line.returnDueDate == null
          ? null
          : parseIsoDate(line.returnDueDate!),
    );
    await _local.updateLineBlockingInterval(
      orderLineId: orderLineId,
      blockedFrom: blockedFrom == null ? null : formatIsoDate(blockedFrom),
      blockedTo: blockedTo == null ? null : formatIsoDate(blockedTo),
    );
  }

  @override
  Future<Result<List<OrderLineEntity>>> getLinesNeedingHandoverReview(
    String orgId,
  ) =>
      safeCall(() async {
        final activeLines = await _local.getLeftStoreLines(orgId);
        final flagged = <OrderLineEntity>[];
        for (final line in activeLines) {
          final summaryRes =
              await _payments.getOrderFinancialSummary(line.orderId);
          final summary = switch (summaryRes) {
            Success(:final data) => data,
            Failure(:final error) => throw error,
          };
          final heldRes = await _payments.getLineDepositHeld(line.id);
          final held = switch (heldRes) {
            Success(:final data) => data,
            Failure(:final error) => throw error,
          };
          if (needsHandoverReview(
            stage: line.stage,
            orderBalance: summary.balance,
            lineSecurityDeposit: line.securityDeposit,
            lineDepositHeld: held,
          )) {
            flagged.add(line);
          }
        }
        return flagged;
      });

  Future<void> _assertNoRentalOverlap({
    required String orgId,
    required String physicalUnitId,
    required DateTime from,
    required DateTime to,
    required DateTime today,
  }) async {
    final existing = await _local.getActiveLinesForUnit(
      orgId: orgId,
      physicalUnitId: physicalUnitId,
    );
    for (final line in existing) {
      if (line.blockedFrom == null) continue;
      final lineFrom = parseIsoDate(line.blockedFrom!);
      final lineTo = effectiveBlockedTo(
        storedBlockedTo:
            line.blockedTo == null ? null : parseIsoDate(line.blockedTo!),
        stage: line.stage,
        hasActualReturn: line.returnDoneAt != null,
        returnDueDate: line.returnDueDate == null
            ? null
            : parseIsoDate(line.returnDueDate!),
        today: today,
      );
      if (lineTo == null) continue;
      if (intervalsOverlap(aFrom: from, aTo: to, bFrom: lineFrom, bTo: lineTo)) {
        throw RentalOverlapError(
          physicalUnitId: physicalUnitId,
          conflictingOrderLineId: line.id,
          blockedFrom: formatIsoDate(lineFrom),
          blockedTo: formatIsoDate(lineTo),
        );
      }
    }
  }

  Future<void> _markUnitSold({
    required ActingContext actor,
    required String physicalUnitId,
    required String orderLineId,
    required String now,
    required List<String> writeKeys,
  }) async {
    final status = await _local.findUnitStatus(
      orgId: actor.orgId,
      unitId: physicalUnitId,
    );
    if (status == null) {
      throw NotFoundError(
        entity: AppEntityType.physicalUnit,
        id: physicalUnitId,
      );
    }
    if (status != PhysicalUnitStatus.available) {
      throw const InvalidStateError(InvalidStateCode.unitNotAvailable);
    }
    final movementId = ActingContext.newId();
    await _local.setUnitStatusWithMovement(
      unitId: physicalUnitId,
      status: PhysicalUnitStatus.sold,
      reason: StockMovementReason.sale,
      movementId: movementId,
      orderLineId: orderLineId,
      actor: actor,
      now: now,
    );
    writeKeys.add(SyncEntity.unit.key(physicalUnitId));
    writeKeys.add(SyncEntity.stockMovement.key(movementId));
  }
}
