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

## Confirmed decisions (December 2026)

- **Partial returns and damage deductions are supported.** When a customer returns a suit, the employee confirms the state of each piece individually, may add optional notes, and records the amount collected from the customer (which may be **more than or less than** the security deposit / safety payment).
- **Deposit settlement model:** security deposits are recorded separately from rental revenue. At return, record the exact damage/fee **deduction** (revenue), **deposit refund** for any remaining deposit, or **extra collection** when fees exceed the deposit; each cash movement affects the daily cashbox when it actually occurs.
- **Suit piece checklist:** each suit is tracked as one barcoded physical unit with a piece checklist (e.g., jacket, pants, vest) confirmed individually at handover and return.
- **Cancellations & refunds:** soft-cancel with required `cancel_reason`, preserving original invoice and payment rows; any returned deposit/payment is recorded as a separate `refund` entry and reserved dates are released. Allowed offline with `can_cancel_order` / `can_refund`.
- **Handover payment & deposit gate:** A suit cannot be handed over until the **full price is paid** (**whole order paid before any suit leaves** on multi-suit orders) and the **security deposit is collected** for that line. An employee may change the security deposit to `0` and hand over without one.

## Questions for the implementation discussion

How do late fees, cancellations and remaining deposit refunds work? Who may close an exception?

## Example to validate with the owner

A returned jacket and missing belt remain separately identifiable. The booking shows an unresolved exception and does not silently refund the deposit.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
