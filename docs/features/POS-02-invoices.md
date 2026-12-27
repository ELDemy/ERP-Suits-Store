# POS-02 · Invoices

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can find and share an accurate invoice while retaining the original paper reference.

## Scope from the feature matrix

Automatic numbering, search by number or customer, PDF generation, Arabic rendering and sharing. Retain photographed invoices and original references.

## Employee workflow

Issue a numbered digital invoice from confirmed transaction details, keep the photographed invoice linked, find it by number or customer and generate an Arabic or English PDF.

## Responsibility and overlap

Own document identity, snapshots, PDF rendering and original references. [POS-01 Checkout](POS-01-checkout.md) supplies totals. [PAY-01 Payments](PAY-01-payments.md) supplies receipts. [MSG-01 WhatsApp](MSG-01-whatsapp.md) handles WhatsApp delivery. Printer support remains open.

Other briefs referencing this feature include [UX-01 Languages](UX-01-languages.md), [CRM-02 Customer accounts](CRM-02-customer-accounts.md), [BKG-01 Booking entry](BKG-01-booking-entry.md), [INV-01 Catalog](INV-01-catalog.md), [POS-01 Checkout](POS-01-checkout.md), [MSG-01 WhatsApp](MSG-01-whatsapp.md), [MIG-01 AppSheet](MIG-01-appsheet.md).

## Confirmed decisions (December 2026)

- Bookings and sales have **separate invoices** with **no mixed lines**.
- Offline digital invoice numbers use a **compact fixed-width numeric string** `{BB}{DDD}{SSSSSS}` (2-digit branch + **3-digit** org-wide device number + 6-digit per-device sequence, e.g. `01002000142`). Store as text to preserve leading zeroes, with a UUID as the real primary key and `UNIQUE (org_id, invoice_number)`. A remote `devices` table assigns a new sequential org-wide `device_num` (independent of branch) on each initial online device provisioning so any authorized account/branch can sign in on the device without collisions (reinstalls/wipes get a new number).

## Questions for the implementation discussion

How are numbers assigned across offline branches? Which details must appear? Can a provisional copy be shared? Which printer and paper sizes are used?

## Example to validate with the owner

Reopen an old invoice after a catalog price change. Original lines, amounts, paper reference and Western digits remain readable.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
