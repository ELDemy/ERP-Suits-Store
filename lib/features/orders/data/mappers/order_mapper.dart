import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/order_entities.dart';

extension OrderRowMapper on Order {
  OrderEntity toEntity() => OrderEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        customerId: customerId,
        orderType: OrderType.fromDb(orderType),
        invoiceNumber: invoiceNumber,
        paperInvoiceRef: paperInvoiceRef,
        subtotal: subtotal,
        discountType:
            discountType == null ? null : DiscountType.fromDb(discountType!),
        discountValue: discountValue,
        discountAmount: discountAmount,
        discountReason: discountReason,
        totalAmount: totalAmount,
        status: OrderStatus.fromDb(status),
        cancelledAt: cancelledAt,
        cancelledBy: cancelledBy,
        cancelReason: cancelReason,
        notes: notes,
      );
}

extension OrderEntityMapper on OrderEntity {
  OrdersCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      OrdersCompanion.insert(
        id: id,
        orgId: orgId,
        branchId: branchId,
        customerId: customerId,
        orderType: orderType.dbValue,
        invoiceNumber: invoiceNumber,
        paperInvoiceRef: Value(paperInvoiceRef),
        subtotal: subtotal,
        discountType: Value(discountType?.dbValue),
        discountValue: Value(discountValue),
        discountAmount: Value(discountAmount),
        discountReason: Value(discountReason),
        totalAmount: totalAmount,
        status: status.dbValue,
        notes: Value(notes),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toCreatePayload({
    required List<String> lineIds,
    required String createdAt,
  }) =>
      {
        SyncPayloadKeys.orderId: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.branchId: branchId,
        SyncPayloadKeys.customerId: customerId,
        SyncPayloadKeys.orderType: orderType.dbValue,
        SyncPayloadKeys.invoiceNumber: invoiceNumber,
        SyncPayloadKeys.paperInvoiceRef: paperInvoiceRef,
        SyncPayloadKeys.subtotal: subtotal,
        SyncPayloadKeys.discountType: discountType?.dbValue,
        SyncPayloadKeys.discountValue: discountValue,
        SyncPayloadKeys.discountAmount: discountAmount,
        SyncPayloadKeys.totalAmount: totalAmount,
        SyncPayloadKeys.lineIds: lineIds,
        SyncPayloadKeys.createdAt: createdAt,
      };
}

extension OrderLineRowMapper on OrderLine {
  OrderLineEntity toEntity() => OrderLineEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        orderId: orderId,
        physicalUnitId: physicalUnitId,
        serviceDescription: serviceDescription,
        unitPrice: unitPrice,
        securityDeposit: securityDeposit,
        depositChangedBy: depositChangedBy,
        depositChangedAt: depositChangedAt,
        damageFee: damageFee,
        stage: OrderLineStage.fromDb(stage),
        fittingDate: fittingDate,
        fittingTime: fittingTime,
        handoverDate: handoverDate,
        handoverTime: handoverTime,
        handoverDoneAt: handoverDoneAt,
        handoverBy: handoverBy,
        returnDueDate: returnDueDate,
        returnDueTime: returnDueTime,
        returnDoneAt: returnDoneAt,
        returnBy: returnBy,
        blockedFrom: blockedFrom,
        blockedTo: blockedTo,
        notes: notes,
      );
}

extension OrderLineEntityMapper on OrderLineEntity {
  OrderLinesCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      OrderLinesCompanion.insert(
        id: id,
        orgId: orgId,
        branchId: branchId,
        orderId: orderId,
        physicalUnitId: Value(physicalUnitId),
        serviceDescription: Value(serviceDescription),
        unitPrice: unitPrice,
        securityDeposit: Value(securityDeposit),
        stage: stage.dbValue,
        fittingDate: Value(fittingDate),
        fittingTime: Value(fittingTime),
        handoverDate: Value(handoverDate),
        handoverTime: Value(handoverTime),
        returnDueDate: Value(returnDueDate),
        returnDueTime: Value(returnDueTime),
        blockedFrom: Value(blockedFrom),
        blockedTo: Value(blockedTo),
        notes: Value(notes),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );
}
