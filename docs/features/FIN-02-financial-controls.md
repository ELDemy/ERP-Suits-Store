# FIN-02 · Financial controls

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An authorized manager can explain an error and its correction without erasing the original transaction.

## Scope from the feature matrix

Income, expenses, customer receivables, supplier payables, reconciliation, traceable corrections with original entry, reason, branch, employee and time.

## Employee workflow

Review income, expenses, receivables and payables. Trace an entry to its source. Apply an authorized correction with reason, actor, branch and time and reconcile the affected views.

## Responsibility and overlap

Own financial control rules and traceable corrections. [FIN-01 Daily cashbox](FIN-01-daily-cashbox.md) supplies cash sessions, [PAY-01 Payments](PAY-01-payments.md) supplies receipts, [CRM-02 Customer accounts](CRM-02-customer-accounts.md) and [SUP-01 Suppliers](SUP-01-suppliers.md) show balances. [REP-02 Reports](REP-02-reports.md) reads corrected results.

Other briefs referencing this feature include [ACC-02 Employees and permissions](ACC-02-employees-and-permissions.md), [CRM-02 Customer accounts](CRM-02-customer-accounts.md), [PAY-01 Payments](PAY-01-payments.md), [SUP-01 Suppliers](SUP-01-suppliers.md), [FIN-01 Daily cashbox](FIN-01-daily-cashbox.md), [REP-02 Reports](REP-02-reports.md).

## Questions for the implementation discussion

Who can reverse an entry, how are closed periods handled and what evidence is required? How are pending offline entries shown?

## Example to validate with the owner

Correcting an incorrect receipt leaves the original accessible and shows the approved change once in the account and report.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
