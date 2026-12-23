# REP-02 · Reports

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An owner can compare business performance and trace a reported figure to its source.

## Scope from the feature matrix

Date range and branch views, combined totals, estimated profit by item or category using recorded cost, expenses, cash flow, inventory, customer and supplier balances, best sellers, most rented pieces, top customers and employee performance.

## Employee workflow

Select authorized branches and dates, compare sale and rental activity, recorded costs, estimated profit, stock, expenses, cash flow and rankings. Review supporting transactions.

## Responsibility and overlap

Own metric definitions and detailed aggregation. [REP-01 Dashboard](REP-01-dashboard.md) summarizes them. [FIN-02 Financial controls](FIN-02-financial-controls.md) supplies corrected entries. [INV-03 Rental assets](INV-03-rental-assets.md) shows per-piece results. Format-specific exports and valuation methods remain open.

Other briefs referencing this feature include [SYS-02 Branches](SYS-02-branches.md), [INV-03 Rental assets](INV-03-rental-assets.md), [FIN-02 Financial controls](FIN-02-financial-controls.md), [REP-01 Dashboard](REP-01-dashboard.md), [OPS-03 Backup and handover](OPS-03-backup-and-handover.md).

## Questions for the implementation discussion

How should revenue, cost, commissions, bundles and missing costs affect profit? Which reports need PDF or spreadsheet export?

## Example to validate with the owner

A combined report includes each authorized branch once and excludes inaccessible records. Identify missing cost data before treating a profit estimate as complete.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
