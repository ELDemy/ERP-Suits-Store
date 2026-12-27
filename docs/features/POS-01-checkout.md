# POS-01 · كاشير · Checkout

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Use كاشير as the Arabic sidebar label. The cashier can finalize a sale or rental without re-entering a customer's booking or advance.

## Scope from the feature matrix

Sale and rental cart, quantities, authorized discounts, partial payments, amounts outstanding and stock movement.

## Employee workflow

In compact windows, open product selection from the labeled plus button above the cart. In the picker, Back sits beside the title and confirmation stays beside the selection count.

From كاشير, open a dedicated picker, search and select products, and return the selection to the cart. The cart can also open from a booking. Then verify lines, quantities, agreed prices and discount authority, review previous payments and confirm checkout.

## Responsibility and overlap

Own cart totals and checkout coordination. [BKG-01 Booking entry](BKG-01-booking-entry.md) supplies existing terms. [PAY-01 Payments](PAY-01-payments.md) records collections, [INV-02 Stock](INV-02-stock.md) moves sale stock, [RNT-01 Availability](RNT-01-availability.md) handles reserved pieces and [POS-02 Invoices](POS-02-invoices.md) issues documents. Sale returns need confirmation.

Other briefs referencing this feature include [ACC-02 Employees and permissions](ACC-02-employees-and-permissions.md), [BKG-01 Booking entry](BKG-01-booking-entry.md), [INV-02 Stock](INV-02-stock.md), [INV-04 Selection and scanning](INV-04-selection-and-scanning.md), [POS-02 Invoices](POS-02-invoices.md), [HR-01 Payroll](HR-01-payroll.md).

## Confirmed decisions (December 2026)

- Bookings and sales are **separate** with **separate invoices** and **no mixed lines** (each order is strictly one type).
- Sale orders optionally support the same **line-level** steps as rentals (piece selection, measurements/tailoring dates, fitting, optional washing, occasion/delivery) **except the customer return date** (and post-return washing).
- Physical pieces are assigned at purchase/booking time.
- **Discounts:** order-level discount only in v1 (fixed amount or percentage), storing `discount_type`, `discount_value`, exact `discount_amount`, and optional reason/note. Controlled by `can_discount` and optional `max_discount_percent` per role.
- **Cancellations & refunds:** soft-cancel (`status = 'cancelled'`, `cancelled_at`, `cancelled_by`, required `cancel_reason`), preserving original invoice and payment rows untouched. Record any money returned as a separate `refund` payment row; release reserved rental dates or return sold units to `available`. Allowed offline with `can_cancel_order` / `can_refund` permission.

## Questions for the implementation discussion

When does inventory change? What are the discount, tax, rounding and refund rules?

## Example to validate with the owner

Open a 1,000 booking that already has a 300 advance. Checkout displays 700 remaining before collecting anything else.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
