# MSG-01 · WhatsApp

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can share a relevant document or prepared message with the intended customer.

## Scope from the feature matrix

Share invoice PDFs, prepared reminders for fittings, pickup, returns and overdue balances. Review promotions for consenting customers and send individually.

## Employee workflow

Choose an invoice, fitting, delivery, return, balance reminder or promotion. Review the recipient, text and attachment. For promotions, check current consent before individual sending.

## Responsibility and overlap

Own WhatsApp preparation and handoff. [POS-02 Invoices](POS-02-invoices.md) supplies the PDF, [CRM-01 Customers](CRM-01-customers.md) supplies contact and consent, [BKG-03 Appointments](BKG-03-appointments.md) supplies dates. [DAY-02 Alerts](DAY-02-alerts.md) handles internal alerts only.

Other briefs referencing this feature include [DAY-02 Alerts](DAY-02-alerts.md), [CRM-01 Customers](CRM-01-customers.md), [POS-02 Invoices](POS-02-invoices.md).

## Questions for the implementation discussion

Which language and templates are approved? What should happen if WhatsApp is unavailable or consent changes after selection?

## Example to validate with the owner

Withdrawing promotional consent removes eligibility. Previewing a reminder or opening the share flow does not mark it delivered.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
