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

## Questions for the implementation discussion

Can customers share numbers? Which documents are required and who may view, change or merge profiles?

## Example to validate with the owner

A phone search returns two matching people for selection without silently merging their invoices.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
