# MIG-01 · AppSheet

**Discussion draft (deferred to Phase 9).** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

> **Owner direction (December 2026):** Keep AppSheet mapping for later. Design the new system cleanly around the target schema; the existing AppSheet data will be refined to fit the new schema during migration. Until then, treat AppSheet fields strictly as a reference for what business data the store needs.

The store can move its AppSheet records without inventing historical facts or recharging customers.

## Scope from the feature matrix

Map old customers, invoices, rentals, appointments, notes, employees, branches and available photos. Trial import, exceptions, reconciliation and acceptance before cutover.

## Employee workflow

Map the 34 named fields, reconcile customers, bookings, visits, notes, staff, branches, amounts, original references and available images. Trial the import, review exceptions and compare totals before cutover.

## Responsibility and overlap

Own source mapping, migration identity, trial runs and reconciliation. [CRM-01 Customers](CRM-01-customers.md), [BKG-01 Booking entry](BKG-01-booking-entry.md), [BKG-03 Appointments](BKG-03-appointments.md), [PAY-01 Payments](PAY-01-payments.md) and [POS-02 Invoices](POS-02-invoices.md) own target meanings. [OPS-03 Backup and handover](OPS-03-backup-and-handover.md) supports recovery. Migration is separate from regular sync.

Other briefs referencing this feature include [OPS-03 Backup and handover](OPS-03-backup-and-handover.md).

## Questions for the implementation discussion

Which fields identify rows? What does باقي المبلغ mean? How should missing dates, shared phone numbers, unknown pieces and inaccessible photos be handled?

## Example to validate with the owner

Repeat a trial import with a missing return date and attachment. No duplicate records or payments appear, and unresolved fields remain listed for review.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
