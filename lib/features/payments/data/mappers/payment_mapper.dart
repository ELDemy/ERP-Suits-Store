import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/domain/money_rules.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/params/payment_params.dart';

extension RecordPaymentParamsMapper on RecordPaymentParams {
  PaymentEntity toEntity({
    required String id,
    required ActingContext actor,
    required String now,
  }) =>
      PaymentEntity(
        id: id,
        orgId: actor.orgId,
        branchId: actor.branchId,
        orderId: orderId,
        orderLineId: orderLineId,
        cashSessionId: cashSessionId,
        kind: kind,
        method: method,
        amount: amount,
        isReversal: isReversal,
        reversesPaymentId: reversesPaymentId,
        reference: reference,
        note: note,
        recordedAt: now,
      );
}

extension PaymentRowMapper on Payment {
  PaymentEntity toEntity() => PaymentEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        orderId: orderId,
        orderLineId: orderLineId,
        cashSessionId: cashSessionId,
        kind: PaymentKind.fromDb(kind),
        method: PaymentMethod.fromDb(method),
        amount: amount,
        isReversal: isReversal,
        reversesPaymentId: reversesPaymentId,
        reference: reference,
        note: note,
        recordedAt: recordedAt,
      );

  PaymentEntry toDomainEntry() => PaymentEntry(
        kind: PaymentKind.fromDb(kind),
        method: PaymentMethod.fromDb(method),
        amount: amount,
        orderLineId: orderLineId,
        isReversal: isReversal,
      );
}

extension PaymentEntityMapper on PaymentEntity {
  PaymentsCompanion toInsertCompanion(ActingContext actor) =>
      PaymentsCompanion.insert(
        id: id,
        orgId: orgId,
        branchId: branchId,
        orderId: orderId,
        orderLineId: Value(orderLineId),
        cashSessionId: Value(cashSessionId),
        kind: kind.dbValue,
        method: method.dbValue,
        amount: amount,
        isReversal: Value(isReversal),
        reversesPaymentId: Value(reversesPaymentId),
        reference: Value(reference),
        note: Value(note),
        recordedAt: recordedAt,
        createdAt: recordedAt,
        editedAt: recordedAt,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  PaymentEntry toDomainEntry() => PaymentEntry(
        kind: kind,
        method: method,
        amount: amount,
        orderLineId: orderLineId,
        isReversal: isReversal,
      );

  Map<String, Object?> toSyncPayload({required String createdBy}) => {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.branchId: branchId,
        SyncPayloadKeys.orderId: orderId,
        SyncPayloadKeys.orderLineId: orderLineId,
        SyncPayloadKeys.cashSessionId: cashSessionId,
        SyncPayloadKeys.kind: kind.dbValue,
        SyncPayloadKeys.method: method.dbValue,
        SyncPayloadKeys.amount: amount,
        SyncPayloadKeys.isReversal: isReversal,
        SyncPayloadKeys.reversesPaymentId: reversesPaymentId,
        SyncPayloadKeys.reference: reference,
        SyncPayloadKeys.note: note,
        SyncPayloadKeys.recordedAt: recordedAt,
        SyncPayloadKeys.createdBy: createdBy,
      };
}
