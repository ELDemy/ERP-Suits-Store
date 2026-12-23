# BKG-03 · Booking schedules

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee can reschedule a visit without losing its connection to the booking.

## Scope from the feature matrix

Schedule, view and reschedule fittings, handovers and returns. Date-only and timed records. Track misses, completion and cancellation.

## Employee workflow

Create or move a fitting, delivery or rental return. Keep date-only values distinct from midnight. Track scheduled time and actual outcome separately, including missed or cancelled visits.

## Responsibility and overlap

Own customer appointment dates and outcomes. Surface the booking calendar under المواعيد. The booking model and booking details remain in their owning features. Laundry and tailoring jobs keep their own schedules. [DAY-01 Appointments](DAY-01-today.md) reads them, [DAY-02 Alerts](DAY-02-alerts.md) schedules alerts and [RNT-01 Availability](RNT-01-availability.md) validates changes affecting a reserved interval. Cancelling a visit alone must not silently cancel a rental.

Other briefs referencing this feature include [DAY-01 Appointments](DAY-01-today.md), [DAY-02 Alerts](DAY-02-alerts.md), [BKG-01 Booking entry](BKG-01-booking-entry.md), [BKG-02 Booking profile](BKG-02-booking-profile.md), [RNT-01 Availability](RNT-01-availability.md), [MSG-01 WhatsApp](MSG-01-whatsapp.md), [MIG-01 AppSheet](MIG-01-appsheet.md).

## Questions for the implementation discussion

Can one order have repeated fittings? Which date edits affect availability? How are misses and time zones determined?

## Example to validate with the owner

Move tomorrow’s fitting to today. It leaves tomorrow’s group, appears once today and does not change an unrelated return date.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
