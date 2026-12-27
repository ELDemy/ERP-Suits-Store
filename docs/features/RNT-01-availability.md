# RNT-01 · Availability

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can decide whether a specific physical suit is free for the requested period.

## Scope from the feature matrix

Individual rental calendar, date search, reservations, overlap prevention using known records, offline warnings and conflict review.

## Employee workflow

Search by interval, inspect the piece calendar and check existing commitments and preparation constraints. Reject known overlaps. Allow offline confirmation with the advisory when no conflict is known locally.

## Responsibility and overlap

Own calendar availability and reservation conflicts. [INV-03 Rental assets](INV-03-rental-assets.md) identifies each piece, [BKG-03 Appointments](BKG-03-appointments.md) stores visits, [RNT-03 Handover and return](RNT-03-handover-and-return.md) owns custody and cancellation workflow, [SYN-02 Synchronization](SYN-02-synchronization.md) surfaces new conflicts on reconnect.

Other briefs referencing this feature include [BKG-01 Booking entry](BKG-01-booking-entry.md), [BKG-03 Appointments](BKG-03-appointments.md), [RNT-03 Handover and return](RNT-03-handover-and-return.md), [INV-03 Rental assets](INV-03-rental-assets.md), [INV-04 Selection and scanning](INV-04-selection-and-scanning.md), [POS-01 Checkout](POS-01-checkout.md), [SYN-01 Offline work](SYN-01-offline-work.md), [SYN-02 Synchronization](SYN-02-synchronization.md).

## Confirmed decisions (December 2026)

- A branch will most probably use one device, two at most. Staff are instructed not to book the same item from two devices, but the system must still handle it.
- The **exact physical piece is assigned at booking/purchase time** (superseding the earlier "assign later" note), so availability and conflict checks run directly at the **piece level (`piece_id`)** from entry.
- Post-return washing defaults to return date + 1 day (send) and wash date + 1 day (return from wash). **`blocked_from`** starts at the earliest of `tailor_send_date`, `pre_wash_send_date`, and `handover_date`. **`blocked_to`** runs through the return-from-wash date (default: return date + 2 days, updating automatically when dates change or using actual return/wash dates once known). Overdue unreturned rentals are treated as blocked through at least `today + 2 days` at query time; damaged units use `status = 'damaged_out_of_service'`; cancelled lines are excluded.
- If two offline devices book the same physical piece for overlapping dates, **keep both bookings and flag a conflict**. No "last one wins" for bookings and no server database constraint rejecting overlaps.
- Revisit during implementation: returned-late bookings vs upcoming `booked` lines, and same-day turnaround (`<=` vs `<`).

## Questions for the implementation discussion

What counts as an overlap on a shared boundary date? How much turnaround/cleaning time is needed? Who resolves competing reservations?

## Example to validate with the owner

Two pieces of the same size can be booked independently. A known overlap for one piece is blocked even if the offline advisory is hidden.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
