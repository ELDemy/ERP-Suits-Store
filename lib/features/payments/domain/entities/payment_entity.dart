import '../../../../core/domain/erp_enums.dart';

final class PaymentEntity {
  const PaymentEntity({
    required this.id,
    required this.orgId,
    required this.branchId,
    required this.orderId,
    this.orderLineId,
    this.cashSessionId,
    required this.kind,
    required this.method,
    required this.amount,
    this.isReversal = false,
    this.reversesPaymentId,
    this.reference,
    this.note,
    required this.recordedAt,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String orderId;
  final String? orderLineId;
  final String? cashSessionId;
  final PaymentKind kind;
  final PaymentMethod method;
  final int amount;
  final bool isReversal;
  final String? reversesPaymentId;
  final String? reference;
  final String? note;
  final String recordedAt;
}

final class OrderFinancialSummary {
  const OrderFinancialSummary({
    required this.totalAmount,
    required this.damageFees,
    required this.mustPay,
    required this.paid,
    required this.balance,
    required this.payments,
  });

  final int totalAmount;
  final int damageFees;
  final int mustPay;
  final int paid;
  final int balance;
  final List<PaymentEntity> payments;
}

