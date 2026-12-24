# Overlapping tasks and ownership

Use this guide with the [feature briefs](README.md). These are proposed boundaries for planning. Confirm the relevant ones with the owner before implementation. “Owns” identifies the feature responsible for a business rule or write. It does not require a separate service, database or Cubit per feature.

## Decide who does what

1. Name the requested outcome and give the task one primary feature ID. List each rule, write and visible result separately.
2. Identify where each change originates, which feature validates and records it, and which features only read it. Multiple screens may invoke the same action. Keep one implementation of the rule.
3. Check existing work, plans, shared files, tables, migrations and tests before editing. A dependency on a feature does not grant permission to change it.
4. If the dependency exists, use its public interface. If it is missing, ask whether to schedule it first, use a scoped fake for a prototype, or include the smallest required change in the plan. A fake cannot count as completed integration.
5. Ask for approval of the affected scope, including shared changes. Keep unrelated follow-ups separate. If two owners appear to make the same decision, stop and clarify which owns it.

## Common intersections

- [UX-02](UX-02-interface.md) owns shared shell and content presentation. [SYS-03](SYS-03-settings.md) presents language selection. [UX-01](UX-01-languages.md) applies it through the existing session Cubit. Both the sidebar and compact navigation must reach the same settings page.
- [HOME-01](HOME-01-product-grid.md) and the [product picker](INV-04-selection-and-scanning.md) share the catalog browser. A shared change to the filter dialog or cards affects both screens. Keep filter inputs per browser instance. Selecting text must preserve the existing [Cashier](POS-01-checkout.md) selection.
- [HOME-01](HOME-01-product-grid.md) owns the product grid. [INV-04](INV-04-selection-and-scanning.md) shares lookup behavior. [POS-01](POS-01-checkout.md) owns the cart and opens a separate picker. Product details from Home form a browsing route.
- [DAY-01](DAY-01-today.md) displays a combined schedule and the booking calendar. [BKG-03](BKG-03-appointments.md) owns customer visits, [OPS-01](OPS-01-laundry.md) owns laundry dates and [OPS-02](OPS-02-tailoring.md) owns tailoring dates. Changing a job updates the schedule without creating a second record.

| User action | Which feature owns each part | What must not happen |
| --- | --- | --- |
| Switch branch | [SYS-01](SYS-01-organizations.md) isolates organizations. [SYS-02](SYS-02-branches.md) selects the branch. [ACC-01](ACC-01-authentication.md) supplies identity. [ACC-02](ACC-02-employees-and-permissions.md) authorizes the branch. | A context change must not reassign historical entries or expose another employee’s pending work. |
| Change display density | [SYS-03](SYS-03-settings.md) stores the choice. [UX-02](UX-02-interface.md) applies it to shared controls. [UX-01](UX-01-languages.md) preserves language and digits. | Individual screens must not persist competing copies of the preference. |
| Start a booking | [BKG-01](BKG-01-booking-entry.md) owns the form. [CRM-01](CRM-01-customers.md) returns a customer. [INV-04](INV-04-selection-and-scanning.md) returns the chosen item. [INV-01](INV-01-catalog.md) supplies catalog data. | Searching, viewing or selecting a piece must not finalize checkout. |
| Change the return date | [BKG-03](BKG-03-appointments.md) owns the visit. [RNT-01](RNT-01-availability.md) validates the reserved interval. [DAY-01](DAY-01-today.md) refreshes the relevant group. [DAY-02](DAY-02-alerts.md) updates reminders. | A conflicting date must not leave the calendar and reservation inconsistent. |
| Complete a fitting | [BKG-02](BKG-02-booking-profile.md) presents the action. [BKG-03](BKG-03-appointments.md) records the visit outcome. [OPS-02](OPS-02-tailoring.md) owns any alteration. [RNT-02](RNT-02-preparation.md) reflects preparation. | Completing a fitting does not automatically mark the suit ready or paid. |
| Receive cleaned clothing | [OPS-01](OPS-01-laundry.md) records the cleaning event. [INV-03](INV-03-rental-assets.md) shows location and history. [RNT-02](RNT-02-preparation.md) reflects outstanding checks. | Laundry receipt is distinct from customer return. |
| Hand over a rental | [RNT-02](RNT-02-preparation.md) owns readiness. [RNT-03](RNT-03-handover-and-return.md) records custody. [BKG-02](BKG-02-booking-profile.md) presents the result. [BKG-03](BKG-03-appointments.md) reflects the appointment outcome. | The same handover must not run twice from the profile and the daily list. |
| Record a deposit or advance | [RNT-03](RNT-03-handover-and-return.md) governs security deposit disposition. [PAY-01](PAY-01-payments.md) records money. [CRM-02](CRM-02-customer-accounts.md) displays customer obligations. [FIN-01](FIN-01-daily-cashbox.md) includes relevant cash effects. | Never treat a refundable deposit as a payment against the rental price without an approved decision. |
| Finalize a booked sale | [POS-01](POS-01-checkout.md) coordinates checkout. [INV-02](INV-02-stock.md) records the sale movement. [PAY-01](PAY-01-payments.md) records new payments. [POS-02](POS-02-invoices.md) issues the document. | Never charge an existing advance again or decrement stock on invoice reprint. |
| Receive a supplier order | [SUP-01](SUP-01-suppliers.md) records receipt details. [INV-02](INV-02-stock.md) owns stock movements. [FIN-02](FIN-02-financial-controls.md) reconciles obligations. | Saving the invoice and receiving goods must not create duplicate inventory. |
| Correct payment or payroll | [FIN-02](FIN-02-financial-controls.md) owns traceable financial corrections. [HR-01](HR-01-payroll.md) owns employee entitlement. [FIN-01](FIN-01-daily-cashbox.md) handles closing effects. | Never edit a historical total in a dashboard to hide an incorrect source entry. |
| Review totals | [REP-02](REP-02-reports.md) defines the metric. [REP-01](REP-01-dashboard.md) summarizes it. [DAY-01](DAY-01-today.md) shows operational work. | A report must not write transactions or count one receipt again through the cashbox. |
| Contact a customer | [DAY-02](DAY-02-alerts.md) alerts staff. [MSG-01](MSG-01-whatsapp.md) prepares the customer message. [CRM-01](CRM-01-customers.md) holds consent. [POS-02](POS-02-invoices.md) provides the PDF. | A staff alert must never independently send a customer message. |
| Reconnect after an outage | [SYN-01](SYN-01-offline-work.md) persists work locally. [SYN-02](SYN-02-synchronization.md) transfers it. [RNT-01](RNT-01-availability.md), [INV-02](INV-02-stock.md) or [PAY-01](PAY-01-payments.md) enforce the affected rules. | Retrying must not repeat the business operation. Never discard an unresolved local record. |
| Import or restore history | [MIG-01](MIG-01-appsheet.md) maps legacy rows. [OPS-03](OPS-03-backup-and-handover.md) restores backups. [SYN-02](SYN-02-synchronization.md) handles ongoing updates. | Imported history and restored records must not trigger fresh receipts, messages or stock reductions. |

## Worked example for a planning discussion

Suppose a booking costs 1,000 and staff collect 300 in advance. Opening checkout should show 700 due. If the customer pays the remaining 700 in cash at pickup, only the 700 is new.

- **Booking task** — [BKG-01](BKG-01-booking-entry.md) passes the advance to [PAY-01](PAY-01-payments.md). Save the returned payment reference. Preserve the paper invoice reference.
- **Checkout task** — [POS-01](POS-01-checkout.md) uses that existing payment and requests one new 700 collection. [POS-02](POS-02-invoices.md) displays the result. Generating a PDF creates no receipt.
- **Closing task** — [FIN-01](FIN-01-daily-cashbox.md) includes cash receipts in the appropriate sessions. A prior day’s advance does not become today’s cash again.
- **Retry test** — Replay the collection after a lost acknowledgement. Expect two legitimate receipts totaling 1,000, a zero balance, and one effect per receipt.

This example tests the integration. It does not authorize building all four tasks together.

## When tasks touch the same code

| Situation | Plan |
| --- | --- |
| Same screen, independent behaviors | Divide by user action. Preserve existing edits and agree on edit order if the same lines change. |
| Same business rule in two screens | Give the rule to one feature. Both callers use its contract. Test the rule once and each caller’s integration. |
| Same shared control, different needs | Check all consumers. Keep feature policy local. Agree any shared API change and regression checks before editing. |
| Two tasks change the same schema or generated output | Sequence the migrations and code generation. Test the combined upgrade. Never silently rewrite an applied migration or replace someone else’s output. |
| Another task already implements the outcome | Link the existing item, identify only the missing behavior and avoid duplicate implementation or double-counting completion. |
| An unexpected dependency appears mid-task | Preserve current work, explain the overlap and options to the owner, and wait for a decision before expanding scope. |

Record the primary ID, other owners, allowed edits, prerequisites, sequence and one integration check in the [implementation plan](../templates/PLAN.md). Track incomplete dependencies in the [handoff](../planning/CURRENT_TASK.md).
