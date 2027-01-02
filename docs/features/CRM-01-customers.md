# CRM-01 · Customers

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

A cashier can identify a returning customer without retyping contact details.

## Scope from the feature matrix

Phone lookup, name, primary and secondary numbers, notes, documents, photos, measurements, consent, appointments and purchase, rental and payment histories.

## Employee workflow

Look up a phone number, review matches, create or select a profile and keep contact details, measurements, documents and consent. Open linked history from that profile.

## Responsibility and overlap

Own customer identity and consent. [BKG-01 Booking entry](BKG-01-booking-entry.md) links a booking. [OPS-02 Tailoring](OPS-02-tailoring.md) records order-specific adjustments. [CRM-02 Customer accounts](CRM-02-customer-accounts.md) presents financial history. [MSG-01 WhatsApp](MSG-01-whatsapp.md) checks promotional consent.

Other briefs referencing this feature include [CRM-02 Customer accounts](CRM-02-customer-accounts.md), [BKG-01 Booking entry](BKG-01-booking-entry.md), [OPS-02 Tailoring](OPS-02-tailoring.md), [MSG-01 WhatsApp](MSG-01-whatsapp.md), [MIG-01 AppSheet](MIG-01-appsheet.md).

## Confirmed decisions (December 2026 – January 2027)

- **Required fields & phone uniqueness:** require **name** and **primary phone** (stored as text to preserve leading zeroes). **No hard `UNIQUE` constraint** on phone number — warn staff on matching numbers so they can pick an existing customer or create a separate profile (e.g., family members sharing a phone).
- **Optional second phone:** customer form includes a primary phone (required) and a secondary phone (optional).
- **Optional ID images (Phase 4):** customer ID photos have **optional front and back slots** (`national_id_front`, `national_id_back`), picked from the device or captured from the phone camera, routed through the existing Backblaze B2 `attachments` queue (`five-star-ids`, `owner_type = 'customer'`, gated by `can_view_customer_ids`).

## Questions for the implementation discussion

Who may edit/archive customer profiles or merge duplicates?

## Example to validate with the owner

A phone search returns two matching people for selection without silently merging their invoices.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
