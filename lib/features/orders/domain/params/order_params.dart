import '../../../../core/domain/erp_enums.dart';
import '../entities/order_entities.dart';

final class CreateOrderParams {
  const CreateOrderParams({
    required this.branchNum,
    required this.customerId,
    required this.orderType,
    required this.lines,
    this.discountType,
    this.discountValue,
    this.discountReason,
    this.paperInvoiceRef,
    this.notes,
    this.initialAdvanceAmount,
    this.initialAdvanceMethod = PaymentMethod.cash,
    this.cashSessionId,
    this.orderId,
  });

  final int branchNum;
  final String customerId;
  final OrderType orderType;
  final List<NewOrderLineInput> lines;
  final DiscountType? discountType;
  final int? discountValue;
  final String? discountReason;
  final String? paperInvoiceRef;
  final String? notes;
  final int? initialAdvanceAmount;
  final PaymentMethod initialAdvanceMethod;
  final String? cashSessionId;
  final String? orderId;
}

final class HandOverLineParams {
  const HandOverLineParams({
    required this.orderLineId,
    this.overrideSecurityDeposit,
    this.collectBalanceAmount,
    this.balanceMethod = PaymentMethod.cash,
    this.collectDepositAmount,
    this.depositMethod = PaymentMethod.cash,
    this.cashSessionId,
  });

  final String orderLineId;
  final int? overrideSecurityDeposit;
  final int? collectBalanceAmount;
  final PaymentMethod balanceMethod;
  final int? collectDepositAmount;
  final PaymentMethod depositMethod;
  final String? cashSessionId;
}

final class ReturnRentalLineParams {
  const ReturnRentalLineParams({
    required this.orderLineId,
    this.damageFee = 0,
    this.pieceStates = const {},
  });

  final String orderLineId;
  final int damageFee;
  final Map<String, (PieceCheckState state, String? note)> pieceStates;
}

final class CancelOrderParams {
  const CancelOrderParams({required this.orderId, required this.reason});

  final String orderId;
  final String reason;
}

