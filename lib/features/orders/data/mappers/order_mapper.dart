import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/availability_rules.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/order_entities.dart';
import '../../domain/params/order_params.dart';

extension CreateOrderParamsMapper on CreateOrderParams {
  OrderEntity toOrderEntity({
    required String id,
    required String invoiceNumber,
    required int subtotal,
    required int discountAmount,
    required int totalAmount,
    required ActingContext actor,
  }) =>
      OrderEntity(
        id: id,
        orgId: actor.orgId,
        branchId: actor.branchId,
        customerId: customerId,
        orderType: orderType,
        invoiceNumber: invoiceNumber,
        paperInvoiceRef: paperInvoiceRef,
        subtotal: subtotal,
        discountType: discountType,
        discountValue: discountValue,
        discountAmount: discountAmount,
        discountReason: discountReason,
        totalAmount: totalAmount,
        status: OrderStatus.active,
        notes: notes,
      );
}

extension NewOrderLineInputMapper on NewOrderLineInput {
  OrderLineEntity toEntity({
    required String id,
    required String orderId,
    required ActingContext actor,
    required DateTime? blockedFrom,
    required DateTime? blockedTo,
  }) =>
      OrderLineEntity(
        id: id,
        orgId: actor.orgId,
        branchId: actor.branchId,
        orderId: orderId,
        physicalUnitId: physicalUnitId,
        serviceDescription: serviceDescription,
        unitPrice: unitPrice,
        securityDeposit: securityDeposit,
        damageFee: 0,
        stage: OrderLineStage.booked,
        fittingDate: fittingDate == null ? null : formatIsoDate(fittingDate!),
        fittingTime: fittingTime,
        handoverDate:
            handoverDate == null ? null : formatIsoDate(handoverDate!),
        handoverTime: handoverTime,
        returnDueDate:
            returnDueDate == null ? null : formatIsoDate(returnDueDate!),
        returnDueTime: returnDueTime,
        blockedFrom: blockedFrom == null ? null : formatIsoDate(blockedFrom),
        blockedTo: blockedTo == null ? null : formatIsoDate(blockedTo),
        notes: notes,
      );
}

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
    required List<OrderLineEntity> lines,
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
        SyncPayloadKeys.lines:
            lines.map((line) => line.toCreateLinePayload()).toList(),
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

  /// Serializes this line into the JSON object expected by `create_order` RPC.
  Map<String, Object?> toCreateLinePayload() => {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.physicalUnitId: physicalUnitId,
        SyncPayloadKeys.serviceDescription: serviceDescription,
        SyncPayloadKeys.unitPrice: unitPrice,
        SyncPayloadKeys.securityDeposit: securityDeposit,
        SyncPayloadKeys.fittingDate: fittingDate,
        SyncPayloadKeys.handoverDate: handoverDate,
        SyncPayloadKeys.returnDueDate: returnDueDate,
        SyncPayloadKeys.blockedFrom: blockedFrom,
        SyncPayloadKeys.blockedTo: blockedTo,
      };
}
