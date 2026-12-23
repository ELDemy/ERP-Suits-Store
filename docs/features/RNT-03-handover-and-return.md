# RNT-03 · Handover and return

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can account for every item handed out and returned, including damaged or missing pieces.

## Scope from the feature matrix

Handover checklist, responsible employees, due dates, overdue items, return inspection, missing pieces, damage, security deposits, deposit refunds, closure and cancellation.

## Employee workflow

Verify the prepared list at pickup, record custody and expected return, receive and inspect items, review the security deposit and close or cancel under agreed rules.

## Responsibility and overlap

Own custody changes, inspections and deposit disposition. [RNT-02 Preparation](RNT-02-preparation.md) supplies readiness. [INV-03 Rental assets](INV-03-rental-assets.md) shows the resulting holder and condition. [PAY-01 Payments](PAY-01-payments.md) records money and [RNT-01 Availability](RNT-01-availability.md) releases or blocks dates.

Other briefs referencing this feature include [BKG-02 Booking profile](BKG-02-booking-profile.md), [RNT-01 Availability](RNT-01-availability.md), [RNT-02 Preparation](RNT-02-preparation.md), [INV-03 Rental assets](INV-03-rental-assets.md), [PAY-01 Payments](PAY-01-payments.md).

## Questions for the implementation discussion

How do partial returns, late fees, damage deductions, cancellations and deposit refunds work? Who may close an exception?

## Example to validate with the owner

A returned jacket and missing belt remain separately identifiable. The booking shows an unresolved exception and does not silently refund the deposit.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
