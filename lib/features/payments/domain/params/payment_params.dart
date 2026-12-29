import '../../../../core/domain/erp_enums.dart';

final class RecordPaymentParams {
  const RecordPaymentParams({
    required this.orderId,
    required this.kind,
    required this.method,
    required this.amount,
    this.orderLineId,
    this.cashSessionId,
    this.isReversal = false,
    this.reversesPaymentId,
    this.reference,
    this.note,
    this.id,
  });

  final String orderId;
  final PaymentKind kind;
  final PaymentMethod method;
  final int amount;
  final String? orderLineId;
  final String? cashSessionId;
  final bool isReversal;
  final String? reversesPaymentId;
  final String? reference;
  final String? note;
  final String? id;
}

