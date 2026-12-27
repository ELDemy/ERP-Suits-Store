# SYS-02 · Branches

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee knows which branch will receive the next transaction.

## Scope from the feature matrix

Add and manage branches, staff assignments, active branch, branch stock, cashbox and transaction history. Owner comparison and combined totals.

## Employee workflow

Choose an authorized branch, show it in the app header and attach it to new work. Keep the originating branch on earlier transactions when the active branch changes.

## Responsibility and overlap

Own branch records and current selection. [ACC-02 Employees and permissions](ACC-02-employees-and-permissions.md) controls assignments. [INV-02 Stock](INV-02-stock.md) owns stock, [FIN-01 Daily cashbox](FIN-01-daily-cashbox.md) owns cash sessions and [REP-02 Reports](REP-02-reports.md) combines authorized results.

Other briefs referencing this feature include [SYS-01 Organizations](SYS-01-organizations.md), [SYS-03 Settings](SYS-03-settings.md), [REP-01 Dashboard](REP-01-dashboard.md).

## Confirmed decisions (December 2026)

- **Device IDs are independent of branches:** each device receives a single sequential `device_num` unique across the **organization** (not per branch) and keeps that number permanently on that device. Any authorized employee/branch can log in on that device (e.g., an owner's phone moving between branches) without colliding invoice numbers.

## Questions for the implementation discussion

Can staff change branches during an open shift or unsaved booking? What happens to a closed branch’s history?

## Example to validate with the owner

A cashier limited to one branch cannot open another through navigation, a direct link or cached results.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
