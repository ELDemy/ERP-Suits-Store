# REP-01 · Dashboard

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An owner can see branch performance and exceptions at a glance.

## Scope from the feature matrix

Daily and monthly sales and rental revenue, counts, employee activity, stock, overdue work, pending tasks and balances under permissions.

## Employee workflow

Choose an authorized scope and daily or monthly period. Review revenue, counts, activity, stock, pending work and balances, with access to relevant details.

## Responsibility and overlap

Own the management summary. [DAY-01 Appointments](DAY-01-today.md) remains the employee work queue. [REP-02 Reports](REP-02-reports.md) defines shared metrics, filters and detailed results. [SYS-02 Branches](SYS-02-branches.md) supplies branch context.

Other briefs referencing this feature include [DAY-01 Appointments](DAY-01-today.md), [REP-02 Reports](REP-02-reports.md).

## Questions for the implementation discussion

Which figures matter first for each role? Are totals based on invoice date, payment date or both? How should stale data be marked?

## Example to validate with the owner

For matching branch, period and freshness, selecting a revenue summary opens a report whose total agrees with it.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
