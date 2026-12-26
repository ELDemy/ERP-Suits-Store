# BKG-02 · Booking profile

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can advance one stage without editing every field in the booking.

## Scope from the feature matrix

Scheduled and actual times, stage history, staff, notes, photos and stage-specific inputs. Record collections at handover. Track readiness separately from payment.

## Employee workflow

Open the booking from Appointments or a customer profile. Show scheduled and actual times, products, payment summary and allowed next actions. Collect only the stage’s inputs and show the updated history.

## Responsibility and overlap

Own the detail view and coordination. [BKG-03 Appointments](BKG-03-appointments.md) owns appointment status, [RNT-02 Preparation](RNT-02-preparation.md) readiness, [RNT-03 Handover and return](RNT-03-handover-and-return.md) rental custody and inspection, and [PAY-01 Payments](PAY-01-payments.md) monetary entries. Completing a fitting must not mark an invoice paid.

Other briefs referencing this feature include [DAY-01 Appointments](DAY-01-today.md).

## Confirmed decisions (December 2026)

- Stages are **line-level** (each item moves independently).
- Step-by-step progression: when tailor date arrives mark **sent to tailor**; when back mark **returned from tailor** and offer an optional **WhatsApp message** action (manual send/review) notifying the customer the suit is ready for pickup/fitting; continue similarly for customer arrival, handover, return, and wash.
- Every phase view displays **all upcoming dates** so staff can see and edit them directly.
- **Previous details** remain editable only after explicitly pressing an **Edit** action (preventing accidental changes).

## Questions for the implementation discussion

Which stages can staff skip, undo or repeat? Which actions require notes, pictures or a manager?

## Example to validate with the owner

Complete a fitting with alteration notes. Its employee and actual time appear in history, while delivery remains pending.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
