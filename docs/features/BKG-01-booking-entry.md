# BKG-01 · Booking entry

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee records a complete customer visit in one form, preserving the speed of the old AppSheet flow.

## Scope from the feature matrix

Sale or rental, customer, branch, staff, booking date, multiple products and accessories, sizes, notes, optional fitting, delivery and applicable return dates, optional times, price, discount, advance, balance, payment method and invoice attachment.

## Employee workflow

Find or create the customer, choose sale or rental, select products, sizes and dates, enter totals and any advance, capture the paper invoice and save. Preserve the employee and branch context.

## Responsibility and overlap

Own the booking draft and coordination. [CRM-01 Customers](CRM-01-customers.md) identifies the customer, [INV-04 Selection and scanning](INV-04-selection-and-scanning.md) selects pieces, [BKG-03 Appointments](BKG-03-appointments.md) schedules appointments and [RNT-01 Availability](RNT-01-availability.md) checks reservation dates. [PAY-01 Payments](PAY-01-payments.md) records advances. [POS-02 Invoices](POS-02-invoices.md) owns invoice references. [POS-01 Checkout](POS-01-checkout.md) owns checkout.

Other briefs referencing this feature include [CRM-01 Customers](CRM-01-customers.md), [INV-04 Selection and scanning](INV-04-selection-and-scanning.md), [POS-01 Checkout](POS-01-checkout.md), [MIG-01 AppSheet](MIG-01-appsheet.md).

## Questions for the implementation discussion

Which inputs block saving? Can drafts reserve stock? When does a booking become a checkout and when is a paper photo required?

## Example to validate with the owner

Save a sale with a delivery date and no fitting. It appears in delivery only. Reopening it shows the selected customer, lines and existing advance.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
