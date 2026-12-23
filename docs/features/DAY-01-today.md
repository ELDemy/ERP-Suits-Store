# DAY-01 · Today

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee can answer “What do I need to prepare, hand out or receive today?” from one screen.

## Scope from the feature matrix

Fittings, deliveries to customers and returns from customers grouped by date. Overdue and Needs Attention views, completed visibility, direct booking access and next actions.

## Employee workflow

Group fitting, delivery and return appointments by the branch’s current date. Show overdue and at-risk work, toggle completed entries and open a selected booking at the relevant step.

## Responsibility and overlap

Own grouping, filtering and navigation. [BKG-03 Appointments](BKG-03-appointments.md) supplies appointments. [BKG-02 Booking profile](BKG-02-booking-profile.md) displays actions. [DAY-02 Alerts](DAY-02-alerts.md) supplies alert reasons. [REP-01 Dashboard](REP-01-dashboard.md) owns management metrics.

Other briefs referencing this feature include [UX-02 Interface](UX-02-interface.md), [DAY-02 Alerts](DAY-02-alerts.md), [BKG-03 Appointments](BKG-03-appointments.md), [REP-01 Dashboard](REP-01-dashboard.md).

## Questions for the implementation discussion

Where do untimed and overdue entries appear? Does each group hide completed work by default?

## Example to validate with the owner

A fitting and handover on one day appear in their own groups. Completing only the fitting leaves delivery outstanding.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
