import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/domain/money_rules.dart';

void main() {
  group('discount & total', () {
    test('computes fixed discount capped at subtotal', () {
      expect(
        calculateDiscountAmount(
          subtotal: 100000,
          discountType: DiscountType.fixed,
          discountValue: 15000,
        ),
        15000,
      );
      expect(
        calculateDiscountAmount(
          subtotal: 100000,
          discountType: DiscountType.fixed,
          discountValue: 200000,
        ),
        100000,
      );
    });

    test('computes integer half-up percent discount', () {
      expect(
        calculateDiscountAmount(
          subtotal: 10050,
          discountType: DiscountType.percent,
          discountValue: 10,
        ),
        1005,
      );
      expect(
        calculateDiscountAmount(
          subtotal: 1005,
          discountType: DiscountType.percent,
          discountValue: 10,
        ),
        101,
      );
      expect(
        calculateOrderTotal(subtotal: 100000, discountAmount: 15000),
        85000,
      );
    });
  });

  group('order balance, deposit, and reversals', () {
    test('tracks price, damage fee, deposit, refund, and mistake reversals', () {
      final payments = [
        // Advance of 300.00 EGP
        const PaymentEntry(
          kind: PaymentKind.advance,
          method: PaymentMethod.cash,
          amount: 30000,
        ),
        // Final price payment of 700.00 EGP
        const PaymentEntry(
          kind: PaymentKind.payment,
          method: PaymentMethod.instapay,
          amount: 70000,
        ),
        // Refundable deposit of 500.00 EGP on line-1 (must NOT count as paid)
        const PaymentEntry(
          kind: PaymentKind.depositIn,
          method: PaymentMethod.cash,
          amount: 50000,
          orderLineId: 'line-1',
        ),
        // Damage deduction of 200.00 EGP from deposit
        const PaymentEntry(
          kind: PaymentKind.damageDeduction,
          method: PaymentMethod.depositApplied,
          amount: 20000,
          orderLineId: 'line-1',
        ),
        // Deposit refund of 300.00 EGP back to customer
        const PaymentEntry(
          kind: PaymentKind.depositRefund,
          method: PaymentMethod.cash,
          amount: 30000,
          orderLineId: 'line-1',
        ),
      ];

      expect(
        calculateOrderPaid(payments),
        120000, // 300 + 700 + 200 damage_deduction
      );
      expect(
        calculateOrderBalance(
          orderTotalAmount: 100000,
          lineDamageFees: const [20000],
          payments: payments,
        ),
        0,
      );
      expect(
        calculateLineDepositHeld(orderLineId: 'line-1', payments: payments),
        0,
      );

      // Mistake reversal on a wrong payment subtracts it without using 'refund'.
      final withMistake = [
        const PaymentEntry(
          kind: PaymentKind.payment,
          method: PaymentMethod.cash,
          amount: 50000,
        ),
        const PaymentEntry(
          kind: PaymentKind.payment,
          method: PaymentMethod.cash,
          amount: 50000,
          isReversal: true,
        ),
      ];
      expect(calculateOrderPaid(withMistake), 0);
    });

    test('damage fee greater than deposit leaves positive balance', () {
      final payments = [
        const PaymentEntry(
          kind: PaymentKind.payment,
          method: PaymentMethod.cash,
          amount: 100000,
        ),
        const PaymentEntry(
          kind: PaymentKind.depositIn,
          method: PaymentMethod.cash,
          amount: 30000,
          orderLineId: 'line-1',
        ),
        const PaymentEntry(
          kind: PaymentKind.damageDeduction,
          method: PaymentMethod.depositApplied,
          amount: 30000,
          orderLineId: 'line-1',
        ),
      ];

      expect(
        calculateOrderBalance(
          orderTotalAmount: 100000,
          lineDamageFees: const [45000],
          payments: payments,
        ),
        15000,
      );
      expect(
        calculateLineDepositHeld(orderLineId: 'line-1', payments: payments),
        0,
      );
    });
  });

  group('handover gate & dynamic review warning', () {
    test('requires whole-order balance <= 0 and line deposit >= required', () {
      expect(
        canHandOverLine(
          orderBalance: 0,
          lineSecurityDeposit: 50000,
          lineDepositHeld: 50000,
        ),
        isTrue,
      );
      expect(
        canHandOverLine(
          orderBalance: 1,
          lineSecurityDeposit: 0,
          lineDepositHeld: 0,
        ),
        isFalse,
      );
      expect(
        canHandOverLine(
          orderBalance: 0,
          lineSecurityDeposit: 50000,
          lineDepositHeld: 49999,
        ),
        isFalse,
      );
      // Waived deposit (0) allows handover once paid.
      expect(
        canHandOverLine(
          orderBalance: 0,
          lineSecurityDeposit: 0,
          lineDepositHeld: 0,
        ),
        isTrue,
      );
    });

    test('derives needsHandoverReview dynamically only after handover', () {
      expect(
        needsHandoverReview(
          stage: OrderLineStage.booked,
          orderBalance: 10000,
          lineSecurityDeposit: 50000,
          lineDepositHeld: 0,
        ),
        isFalse,
      );
      expect(
        needsHandoverReview(
          stage: OrderLineStage.handedOver,
          orderBalance: 10000,
          lineSecurityDeposit: 0,
          lineDepositHeld: 0,
        ),
        isTrue,
      );
      expect(
        needsHandoverReview(
          stage: OrderLineStage.handedOver,
          orderBalance: 0,
          lineSecurityDeposit: 0,
          lineDepositHeld: 0,
        ),
        isFalse,
      );
    });
  });

  group('cash session expected cash', () {
    test('counts cash method only and ignores damage_deduction', () {
      final sessionPayments = [
        const PaymentEntry(
          kind: PaymentKind.advance,
          method: PaymentMethod.cash,
          amount: 20000,
        ),
        const PaymentEntry(
          kind: PaymentKind.depositIn,
          method: PaymentMethod.cash,
          amount: 50000,
          orderLineId: 'line-1',
        ),
        const PaymentEntry(
          kind: PaymentKind.payment,
          method: PaymentMethod.instapay,
          amount: 80000,
        ),
        const PaymentEntry(
          kind: PaymentKind.damageDeduction,
          method: PaymentMethod.depositApplied,
          amount: 10000,
          orderLineId: 'line-1',
        ),
        const PaymentEntry(
          kind: PaymentKind.depositRefund,
          method: PaymentMethod.cash,
          amount: 15000,
          orderLineId: 'line-1',
        ),
        const PaymentEntry(
          kind: PaymentKind.refund,
          method: PaymentMethod.cash,
          amount: 5000,
        ),
      ];

      expect(
        calculateCashSessionExpected(
          openingCash: 10000,
          sessionPayments: sessionPayments,
        ),
        60000, // 100 + 200 + 500 - 150 - 50
      );
    });
  });
}
