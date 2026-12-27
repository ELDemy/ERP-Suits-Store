# OPS-02 · Tailoring

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

The workshop can follow an alteration from fitting notes through pickup.

## Scope from the feature matrix

Customer and order links, measurements, alterations, assigned work, due dates, progress, cost, payments, balance and pickup.

## Employee workflow

Link the customer, order and piece, record measurements, requested changes, assignee, cost and deadline. Track progress and show payments and outstanding amounts.

## Responsibility and overlap

Supply scheduled work to [DAY-01 Appointments](DAY-01-today.md). Changes remain on the original tailoring order. Include all scheduled work in the إرسال and استلام subsections. Preserve any separate deadline and actual completion time on the source record.

Own tailoring work and order-specific measurements. [CRM-01 Customers](CRM-01-customers.md) owns the reusable profile. [PAY-01 Payments](PAY-01-payments.md) records payments and [RNT-02 Preparation](RNT-02-preparation.md) checks completion.

Other briefs referencing this feature include [CRM-01 Customers](CRM-01-customers.md), [RNT-02 Preparation](RNT-02-preparation.md), [INV-03 Rental assets](INV-03-rental-assets.md).

## Confirmed decisions (December 2026)

- No supplier accounts for tailoring (sent/received workflow with dates).
- **Standalone jobs allowed:** `order_line_id`, `physical_unit_id`, and `customer_id` are all nullable so tailoring jobs can be (a) tied to an order line, (b) standalone for a **store-owned unit** sent for repair/alteration (job-only, no customer payment), or (c) standalone for a **customer's own garment** billed via a `service` order (`orders.order_type = 'service'`) and normal `payments` rows (no duplicate `paid_amount` column on `tailoring_jobs`).

## Questions for the implementation discussion

Which measurements and units are needed? Does a change update the customer profile? How are additional charges approved?

## Example to validate with the owner

Changing a measurement on one alteration preserves the history of the earlier order and shows the new work against the correct booking.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
