/// Pure Dart money, deposit, handover gate, and cash session rules.
///
/// All monetary values are integer minor units (piasters, `EGP x 100`).
/// No VAT/tax calculation is applied in v1.
library;

import 'erp_enums.dart';

/// Immutable projection of a `payments` row used by financial formulas.
final class PaymentEntry {
  const PaymentEntry({
    required this.kind,
    required this.method,
    required this.amount,
    this.orderLineId,
    this.isReversal = false,
  }) : assert(amount > 0, 'Payment amount must be strictly positive');

  final PaymentKind kind;
  final PaymentMethod method;
  final int amount;
  final String? orderLineId;
  final bool isReversal;

  /// `+1` for normal entries, `-1` for mistake-reversal rows (`isReversal`).
  int get reversalSign => isReversal ? -1 : 1;
}

/// Computes exact order-level discount amount in piasters.
///
/// Percent discounts use integer half-up rounding: `(subtotal * percent + 50) ~/ 100`.
/// Result is always clamped to `[0, subtotal]`.
int calculateDiscountAmount({
  required int subtotal,
  DiscountType? discountType,
  int? discountValue,
}) {
  if (subtotal < 0) {
    throw RangeError.value(subtotal, 'subtotal', 'Must be >= 0');
  }
  if (discountType == null || discountValue == null || discountValue == 0) {
    return 0;
  }
  if (discountValue < 0) {
    throw RangeError.value(discountValue, 'discountValue', 'Must be >= 0');
  }
  final raw = switch (discountType) {
    DiscountType.fixed => discountValue,
    DiscountType.percent =>
      discountValue > 100
          ? throw RangeError.range(discountValue, 0, 100, 'discountValue')
          : (subtotal * discountValue + 50) ~/ 100,
  };
  return raw > subtotal ? subtotal : raw;
}

/// Computes `orders.total_amount = subtotal - discount_amount`.
int calculateOrderTotal({
  required int subtotal,
  required int discountAmount,
}) {
  if (subtotal < 0) {
    throw RangeError.value(subtotal, 'subtotal', 'Must be >= 0');
  }
  if (discountAmount < 0 || discountAmount > subtotal) {
    throw RangeError.range(discountAmount, 0, subtotal, 'discountAmount');
  }
  return subtotal - discountAmount;
}

/// Computes `must_pay = order.total_amount + SUM(order_lines.damage_fee)`.
int calculateOrderMustPay({
  required int orderTotalAmount,
  required Iterable<int> lineDamageFees,
}) {
  var total = orderTotalAmount;
  for (final fee in lineDamageFees) {
    if (fee < 0) {
      throw RangeError.value(fee, 'damageFee', 'Must be >= 0');
    }
    total += fee;
  }
  return total;
}

/// Computes net amount paid against an order price and damage fees:
/// `paid = SUM(advance + payment + damage_deduction - refund)`
/// with `isReversal` rows applying the opposite sign.
int calculateOrderPaid(Iterable<PaymentEntry> payments) {
  var paid = 0;
  for (final entry in payments) {
    final delta = switch (entry.kind) {
      PaymentKind.advance ||
      PaymentKind.payment ||
      PaymentKind.damageDeduction =>
        entry.amount,
      PaymentKind.refund => -entry.amount,
      PaymentKind.depositIn || PaymentKind.depositRefund => 0,
    };
    paid += delta * entry.reversalSign;
  }
  return paid;
}

/// Computes remaining order balance: `balance = must_pay - paid`.
int calculateOrderBalance({
  required int orderTotalAmount,
  required Iterable<int> lineDamageFees,
  required Iterable<PaymentEntry> payments,
}) {
  final mustPay = calculateOrderMustPay(
    orderTotalAmount: orderTotalAmount,
    lineDamageFees: lineDamageFees,
  );
  return mustPay - calculateOrderPaid(payments);
}

/// Computes refundable security deposit currently held for one order line:
/// `deposit_held = SUM(deposit_in - damage_deduction - deposit_refund)`
/// with `isReversal` rows applying the opposite sign.
int calculateLineDepositHeld({
  required String orderLineId,
  required Iterable<PaymentEntry> payments,
}) {
  var held = 0;
  for (final entry in payments) {
    if (entry.orderLineId != orderLineId) continue;
    final delta = switch (entry.kind) {
      PaymentKind.depositIn => entry.amount,
      PaymentKind.damageDeduction || PaymentKind.depositRefund => -entry.amount,
      PaymentKind.advance ||
      PaymentKind.payment ||
      PaymentKind.refund =>
        0,
    };
    held += delta * entry.reversalSign;
  }
  return held;
}

/// Computes expected physical cash in a shift drawer.
///
/// Only `method == PaymentMethod.cash` affects the cash drawer.
/// `damage_deduction` is always non-cash revenue recognition from deposit.
int calculateCashSessionExpected({
  required int openingCash,
  required Iterable<PaymentEntry> sessionPayments,
}) {
  var expected = openingCash;
  for (final entry in sessionPayments) {
    if (entry.method != PaymentMethod.cash) continue;
    final delta = switch (entry.kind) {
      PaymentKind.advance ||
      PaymentKind.payment ||
      PaymentKind.depositIn =>
        entry.amount,
      PaymentKind.refund || PaymentKind.depositRefund => -entry.amount,
      PaymentKind.damageDeduction => 0,
    };
    expected += delta * entry.reversalSign;
  }
  return expected;
}

/// Handover payment & deposit gate:
/// whole order must have `balance <= 0` AND the line must hold at least its
/// `security_deposit` (which staff may explicitly waive by changing to `0`).
bool canHandOverLine({
  required int orderBalance,
  required int lineSecurityDeposit,
  required int lineDepositHeld,
}) =>
    orderBalance <= 0 && lineDepositHeld >= lineSecurityDeposit;

/// Dynamic review flag for synced handovers that violate payment/deposit rules.
///
/// Confirmed owner decision: derive dynamically (no stored column on
/// `order_lines`) so collecting the missing money or waiving the deposit clears
/// the warning everywhere automatically.
bool needsHandoverReview({
  required OrderLineStage stage,
  required int orderBalance,
  required int lineSecurityDeposit,
  required int lineDepositHeld,
}) {
  final hasLeftStore = stage == OrderLineStage.handedOver ||
      stage == OrderLineStage.returned ||
      stage == OrderLineStage.closed;
  if (!hasLeftStore) return false;
  return !canHandOverLine(
    orderBalance: orderBalance,
    lineSecurityDeposit: lineSecurityDeposit,
    lineDepositHeld: lineDepositHeld,
  );
}
