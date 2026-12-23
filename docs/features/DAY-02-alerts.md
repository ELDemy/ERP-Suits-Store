# DAY-02 · Alerts

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff learn about a delay early enough to act on it.

## Scope from the feature matrix

Upcoming and missed appointments, preparation delays, late returns, unfinished laundry and tailoring. In-app alerts and Android push including when closed.

## Employee workflow

Evaluate appointment and preparation deadlines, show the reason for attention and link to the affected record. Deliver Android push reminders when the app is closed, subject to notification availability.

## Responsibility and overlap

Own staff alert timing, recipients and delivery. [BKG-03 Appointments](BKG-03-appointments.md) supplies dates, [RNT-02 Preparation](RNT-02-preparation.md) supplies readiness and [DAY-01 Appointments](DAY-01-today.md) displays attention items. [MSG-01 WhatsApp](MSG-01-whatsapp.md) handles customer messages.

Other briefs referencing this feature include [DAY-01 Appointments](DAY-01-today.md), [BKG-03 Appointments](BKG-03-appointments.md), [RNT-02 Preparation](RNT-02-preparation.md), [OPS-01 Laundry](OPS-01-laundry.md), [MSG-01 WhatsApp](MSG-01-whatsapp.md).

## Questions for the implementation discussion

How far ahead should alerts fire? Which employees receive them, and what cancels or escalates them?

## Example to validate with the owner

Rescheduling a fitting removes the obsolete reminder. An unfinished alteration near pickup still has its own warning.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
