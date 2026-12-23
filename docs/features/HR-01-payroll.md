# HR-01 · Payroll

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

A manager can explain an employee’s pay for a period and see prior payments.

## Scope from the feature matrix

Salary history, sale and rental commissions, deductions, prior payments, amounts due and payments.

## Employee workflow

Review salary history, eligible sale and rental commissions, deductions and prior payments. Calculate the remaining amount under the approved formula and record payroll history.

## Responsibility and overlap

Own pay periods, commission calculations and payroll records. [ACC-02 Employees and permissions](ACC-02-employees-and-permissions.md) owns employee access, [POS-01 Checkout](POS-01-checkout.md) supplies checkout facts and [FIN-01 Daily cashbox](FIN-01-daily-cashbox.md) reflects applicable cash disbursements. Bonuses and advances remain open.

## Questions for the implementation discussion

Which employee earns commission, at which stage, and on what amount? How do cancellations affect it? Are advances or bonuses needed?

## Example to validate with the owner

A previously recorded payroll payment reduces the displayed amount due exactly once. A cashier without payroll access cannot view the calculation.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
