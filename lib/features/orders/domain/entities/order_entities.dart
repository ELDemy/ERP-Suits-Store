import '../../../../core/domain/erp_enums.dart';

final class OrderEntity {
  const OrderEntity({
    required this.id,
    required this.orgId,
    required this.branchId,
    required this.customerId,
    required this.orderType,
    required this.invoiceNumber,
    this.paperInvoiceRef,
    required this.subtotal,
    this.discountType,
    this.discountValue,
    required this.discountAmount,
    this.discountReason,
    required this.totalAmount,
    required this.status,
    this.cancelledAt,
    this.cancelledBy,
    this.cancelReason,
    this.notes,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String customerId;
  final OrderType orderType;
  final String invoiceNumber;
  final String? paperInvoiceRef;
  final int subtotal;
  final DiscountType? discountType;
  final int? discountValue;
  final int discountAmount;
  final String? discountReason;
  final int totalAmount;
  final OrderStatus status;
  final String? cancelledAt;
  final String? cancelledBy;
  final String? cancelReason;
  final String? notes;
}

final class OrderLineEntity {
  const OrderLineEntity({
    required this.id,
    required this.orgId,
    required this.branchId,
    required this.orderId,
    this.physicalUnitId,
    this.serviceDescription,
    required this.unitPrice,
    required this.securityDeposit,
    this.depositChangedBy,
    this.depositChangedAt,
    required this.damageFee,
    required this.stage,
    this.fittingDate,
    this.fittingTime,
    this.handoverDate,
    this.handoverTime,
    this.handoverDoneAt,
    this.handoverBy,
    this.returnDueDate,
    this.returnDueTime,
    this.returnDoneAt,
    this.returnBy,
    this.blockedFrom,
    this.blockedTo,
    this.notes,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String orderId;
  final String? physicalUnitId;
  final String? serviceDescription;
  final int unitPrice;
  final int securityDeposit;
  final String? depositChangedBy;
  final String? depositChangedAt;
  final int damageFee;
  final OrderLineStage stage;
  final String? fittingDate;
  final String? fittingTime;
  final String? handoverDate;
  final String? handoverTime;
  final String? handoverDoneAt;
  final String? handoverBy;
  final String? returnDueDate;
  final String? returnDueTime;
  final String? returnDoneAt;
  final String? returnBy;
  final String? blockedFrom;
  final String? blockedTo;
  final String? notes;
}

final class NewOrderLineInput {
  const NewOrderLineInput({
    this.id,
    this.physicalUnitId,
    this.serviceDescription,
    required this.unitPrice,
    this.securityDeposit = 0,
    this.fittingDate,
    this.fittingTime,
    this.handoverDate,
    this.handoverTime,
    this.returnDueDate,
    this.returnDueTime,
    this.notes,
    this.pieceChecklist = const [],
  });

  final String? id;
  final String? physicalUnitId;
  final String? serviceDescription;
  final int unitPrice;
  final int securityDeposit;
  final DateTime? fittingDate;
  final String? fittingTime;
  final DateTime? handoverDate;
  final String? handoverTime;
  final DateTime? returnDueDate;
  final String? returnDueTime;
  final String? notes;
  final List<(String key, String label)> pieceChecklist;
}

final class CreatedOrderResult {
  const CreatedOrderResult({required this.order, required this.lines});

  final OrderEntity order;
  final List<OrderLineEntity> lines;
}

