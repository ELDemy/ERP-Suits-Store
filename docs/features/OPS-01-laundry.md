# OPS-01 · Laundry

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can find a piece sent for cleaning and see when it is expected back.

## Scope from the feature matrix

Send, receive, staff, dates, expected return, delays and item cleaning history.

## Employee workflow

Select the piece, record dispatch, employee and expected return, then record actual receipt. Retain earlier cleaning cycles and report outstanding work.

## Responsibility and overlap

Supply scheduled work to [DAY-01 Appointments](DAY-01-today.md). Changes remain on the original laundry order. Include all scheduled work in the إرسال and استلام subsections. Preserve any separate deadline and actual completion time on the source record.

Own laundry jobs and cleaning history. [INV-03 Rental assets](INV-03-rental-assets.md) shows location. [RNT-02 Preparation](RNT-02-preparation.md) consumes completion for preparation. [DAY-02 Alerts](DAY-02-alerts.md) sends delay alerts.

Other briefs referencing this feature include [RNT-02 Preparation](RNT-02-preparation.md), [INV-03 Rental assets](INV-03-rental-assets.md).

## Confirmed decisions (December 2026)

- No supplier accounts for washing/laundry (sent/received workflow with dates).
- **Standalone jobs allowed:** `order_line_id`, `physical_unit_id`, and `customer_id` are all nullable so laundry jobs can be (a) tied to an order line, (b) standalone for a **store-owned unit** sent for cleaning (job-only), or (c) standalone for a **customer's own garment** billed via a `service` order (`orders.order_type = 'service'`) and normal `payments` rows.

## Questions for the implementation discussion

Are there multiple laundries, batch dispatches or partial receipts? What indicates a failed cleaning?

## Example to validate with the owner

Receiving one piece from a batch updates only that piece. The others still show outstanding cleaning.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
