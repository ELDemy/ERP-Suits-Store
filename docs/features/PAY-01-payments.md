# PAY-01 · Payments

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee can record money received or refunded once and explain how it was allocated.

## Scope from the feature matrix

Record cash, Vodafone Cash, InstaPay and bank payments, advances, allocations, partial collections and remaining balances. Recording a method does not imply processing transfers through its provider.

## Employee workflow

Select a payment method and amount, link it to the correct obligation, distinguish price advances from refundable deposits and preserve actor, branch and receipt reference.

## Responsibility and overlap

Own payment entries and allocations, regardless of the initiating screen. [CRM-02 Customer accounts](CRM-02-customer-accounts.md) and [FIN-01 Daily cashbox](FIN-01-daily-cashbox.md) read the result. [FIN-02 Financial controls](FIN-02-financial-controls.md) handles authorized corrections. [RNT-03 Handover and return](RNT-03-handover-and-return.md) decides deposit treatment. Recording a method does not transfer money.

Other briefs referencing this feature include [CRM-02 Customer accounts](CRM-02-customer-accounts.md), [BKG-01 Booking entry](BKG-01-booking-entry.md), [BKG-02 Booking profile](BKG-02-booking-profile.md), [RNT-03 Handover and return](RNT-03-handover-and-return.md), [OPS-02 Tailoring](OPS-02-tailoring.md), [POS-01 Checkout](POS-01-checkout.md), [POS-02 Invoices](POS-02-invoices.md), [SUP-01 Suppliers](SUP-01-suppliers.md), [FIN-01 Daily cashbox](FIN-01-daily-cashbox.md), [FIN-02 Financial controls](FIN-02-financial-controls.md), [SYN-02 Synchronization](SYN-02-synchronization.md), [MIG-01 AppSheet](MIG-01-appsheet.md).

## Confirmed decisions (December 2026)

- **Split payment methods are allowed** on a single order (e.g., 500 cash + 500 InstaPay as separate payment entries).
- **Every payment links to an order** (no unallocated customer wallet or credit balance in v1).
- Transfer **reference numbers are optional** for non-cash methods (Vodafone Cash, InstaPay, bank transfer).
- **Security deposit accounting:** deposits collected are tracked separately from rental revenue (`deposit_in`). At return, record any damage/fee **deduction** (recognized as revenue), any **deposit refund** returned to the customer, and any **extra collection** if fees exceed the deposit. Every physical cash movement affects the daily cashbox on the day it occurs.
- **Money storage & tax:** store all monetary values as **integer minor units (piasters, `EGP × 100`)** with no VAT/tax calculation in v1.

## Questions for the implementation discussion

Which offline collections are permitted? (Payment corrections follow [FIN-02](FIN-02-financial-controls.md).)

## Example to validate with the owner

Retrying the same 300 cash collection after reconnect creates one receipt and one cashbox effect. A different legitimate 300 collection remains distinct.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
