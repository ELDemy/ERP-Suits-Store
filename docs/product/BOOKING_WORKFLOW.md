# From AppSheet to the booking screen

Applies to CRM-01, BKG-01 through BKG-03, DAY-01, RNT-01 through RNT-03 and MIG-01.

## What employees do today

1. Open one form. Record name, one or two phone numbers, service, employee, branch, suit description, size and amounts.
2. Enter fitting (بروفة), delivery to the customer (تسليم) and return from the customer (استلام) as applicable. Capture the invoice.
3. Open today's appointments. A record appears in each group with a matching date.
4. Select the record, open its profile, press the next action and enter only the information needed at this stage.

Preserve these few steps. Replace the free-text suit description with a product and piece selection workflow. Preserve original text on import where a match is uncertain. The exact picker remains open.

## Confirmed lifecycle (December 2026)

All stages and dates are **line-level** (each item moves independently). Bookings and sales are separate orders with separate invoices and **no mixed lines**.

- **At rental booking entry:** Customer selects and tries on the exact physical piece. If modifications are needed, staff record body measurements, assign a tailor, and set tailor send and receive dates. Staff also set the customer fitting date, optional pre-pickup washing date, occasion date, and customer return date/time. Post-return washing defaults to **return date + 1 day** (send) and **wash date + 1 day** (return from wash). Conflict blocking (`blocked_to`) runs through the **return-from-wash date** (adjusting automatically if edited).
- **Phase progression:** Mark tailor sent → mark tailor returned (with an optional manual **WhatsApp** action to tell the customer the suit is ready for pickup/fitting) → advance through customer fitting/handover/return/wash. Every phase displays **all upcoming dates** directly editable; **previous details** are editable only after pressing an explicit **Edit** action.
- **Sale orders:** Support the same optional steps (piece selection, measurements/tailoring, fitting, washing, occasion/delivery) **except the customer return date** and post-return washing.

## Proposed flow for discussion

| Moment | Employee sees | Record on completion |
| --- | --- | --- |
| حجز جديد | Phone lookup, customer, sale or rental, product lines and sizes, dates, charges, invoice | Booking reference, branch, employee, advance and attachments |
| تأكيد إتمام البروفة | Fitting details if scheduled | Actual completion, employee, notes, alterations and optional photo |
| تأكيد جاهزية الطلب | Laundry, workshop and preparation checks | Readiness and responsibility |
| تأكيد التسليم | Selected pieces, outstanding amount, receipt and checklist | Handover, employee, collections, notes, photo and items handed out |
| تأكيد الاستلام | Rental pieces expected back | Receiving employee, actual return, condition and exceptions |
| إنهاء الحجز | Inspection, deposit and unresolved items | Closure following the approved settlement policy |

A sale may skip fitting and has no scheduled rental return. Rental handover creates an outstanding return. Do not infer that completion settles an outstanding balance. Ask about the order of preparation and fitting, missing dates, exceptions and permitted skips before implementing the state transitions.

## AppSheet field map

The shared sample had 183 completed records, 162 rentals and 21 purchases. Of these, 20 purchases omitted fitting dates and 4 rentals omitted return dates. Observed schedule values were dates without clock times. The sample alone cannot establish cancellation or in-progress behavior. Keep dates without times distinct from midnight.

The 34 named fields below retain original spelling and group related columns. Names are trimmed for display.

| Source columns | Destination meaning |
| --- | --- |
| اسم العميل، رقم الموبايل، رقم موبايل اضافي | Customer name and phone strings, preserving leading zeroes |
| الخدمة، التاريخ، مسئول الحجز، الفرع | Sale or rental, booking date, employee and branch |
| كود البدله، مقاس البدله | Original description, size and reviewed product mapping |
| السعر، المقدم، الباقي | Original amounts and balance for reconciliation |
| موعد البروفه، حاله1، البروفه، مسئول بروفه، صوره 2، ملاحظات 2 | Scheduled fitting, legacy flags, employee, photo and notes |
| موعد تسليم العميل، حاله2، التسليم، مسئول التسليم، باقي المبلغ، صوره 3، ملاحظات 3 | Scheduled handover, legacy flags, employee, amount to clarify, photo and notes |
| موعد الاستلام من العميل، حاله3، تم الاستلام من العميل، مسئول الاستلام، ملاحظات 4 | Expected return, legacy flags, receiving employee and notes |
| رقم الفاتوره، صوره، ملاحظات، حالة العميل | Invoice reference, image, notes and original completion label |

## Migration checks

- Use authorized staging data outside the repository. Preserve source identifiers and agree a repeatable import key. A phone number alone cannot establish identity.
- Confirm mixed date formats, digit separators, blank values, legacy status flags and whether باقي المبلغ is a payment or an outstanding amount. Do not generate a second receipt from an ambiguous field.
- Map staff, branches and products per organization. List missing attachments, unmatched records and ambiguous matches for review.
- Trial a repeat import and compare counts, totals, balances, schedules, duplicate records and attachment links. Rehearse recovery and obtain approval before production cutover.

## Examples for the next discussion

- A sale without a fitting appears only under delivery on its due date.
- A fitting and handover on the same day appear separately. Completing the fitting leaves the handover outstanding.
- A rental returned with damage needs an inspection decision. Ask who can close it and how the deposit is treated.
- An imported rental with no return date requires review. Do not invent a date or mark it overdue automatically.
