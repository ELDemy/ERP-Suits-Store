# FIN-01 · Daily cashbox

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

A cashier can reconcile physical cash at closing and distinguish other payment methods.

## Scope from the feature matrix

Opening balance, receipts, store expenses, deposits, withdrawals, payment method totals, expected and actual cash and closing differences.

## Employee workflow

Record opening cash and actual count, show receipts, expenses, deposits and withdrawals by method, compare expected with counted cash and report a difference.

## Responsibility and overlap

Own cash sessions, counts and closing. [PAY-01 Payments](PAY-01-payments.md) supplies transaction receipts. [FIN-02 Financial controls](FIN-02-financial-controls.md) owns correction and reconciliation policy. A security deposit and a cashbox movement have different business meanings.

Other briefs referencing this feature include [SYS-02 Branches](SYS-02-branches.md), [PAY-01 Payments](PAY-01-payments.md), [FIN-02 Financial controls](FIN-02-financial-controls.md), [HR-01 Payroll](HR-01-payroll.md).

## Confirmed decisions (December 2026)

- **One cashbox session per employee per shift** (each cashier has their own drawer/accountability within their branch).
- **Closing a cashbox session is allowed offline.**
- **Closing differences:** approved by `can_approve_cash_difference` (default: Owner & Branch Manager), recording `resolved_by`, `resolved_at`, and `resolution_note`.

## Questions for the implementation discussion

Who approves later historical corrections (outside closing differences)?

## Example to validate with the owner

With 500 opening cash, 100 cash received and 200 by bank, expected physical cash is 600 before other movements. Counting 590 shows a 10 shortage.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
