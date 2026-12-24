# Feature briefs

These 38 briefs summarize the current understanding of the [feature matrix](../product/FEATURE_MATRIX.md). They are discussion starters. None is an approved plan. The matrix distinguishes planned work from options and longer-term ideas.

1. Open the requested brief. Read its responsibility boundaries and [overlapping tasks](OVERLAPS.md). A reference to another feature does not authorize editing it.
2. Revisit new or substantial feature work with the owner. Record confirmed answers in the existing brief using the [feature template](../templates/FEATURE.md) as needed. Keep unresolved questions separate. Do not create a second brief for the same ID.
3. Implement small, clear requests directly. For new features and substantial changes, present the plan in chat and obtain explicit approval under [agent rules 2–4](../../AGENTS.md). A plan link in a brief points to the optional template. Only create a separate file with owner agreement.

For every feature include access by organization and branch, offline behavior, Arabic and English with Western digits, and Windows review before Android. See the [workflow](../development/WORKFLOW.md) and [testing checklist](../development/TESTING.md).

## Foundation and access

- [SYS-01 · Organizations](SYS-01-organizations.md) — A store owner can run the same ERP as another business without sharing staff, records or branding.
- [SYS-02 · Branches](SYS-02-branches.md) — An employee knows which branch will receive the next transaction.
- [ACC-01 · Authentication](ACC-01-authentication.md) — An employee can sign in on a shared computer and end the session without exposing the previous employee’s data.
- [ACC-02 · Employees and permissions](ACC-02-employees-and-permissions.md) — The owner delegates specific actions at specific branches without granting every employee full access.
- [UX-01 · Languages](UX-01-languages.md) — Staff can switch between Arabic and English while keeping the same booking and recognizable numbers.
- [UX-02 · Interface](UX-02-interface.md) — Employees can use the same controls predictably on a resizable Windows PC and a touch device.
- [SYS-03 · Settings](SYS-03-settings.md) — Employees can change their own preferences while managers control authorized store settings.

## Daily work and booking

- [HOME-01 · Product grid](HOME-01-product-grid.md) — Search and filter products from الرئيسية.
- [DAY-01 · Appointments](DAY-01-today.md) — View five stacked appointment groups under المواعيد, including laundry and tailoring.
- [DAY-02 · Alerts](DAY-02-alerts.md) — Staff learn about a delay early enough to act on it.
- [CRM-01 · Customers](CRM-01-customers.md) — A cashier can identify a returning customer without retyping contact details.
- [CRM-02 · Customer accounts](CRM-02-customer-accounts.md) — Staff can explain what a customer owes and which receipts reduced the balance.
- [BKG-01 · Booking entry](BKG-01-booking-entry.md) — An employee records a complete customer visit in one form, preserving the speed of the old AppSheet flow.
- [BKG-02 · Booking profile](BKG-02-booking-profile.md) — Staff can advance one stage without editing every field in the booking.
- [BKG-03 · Booking schedules](BKG-03-appointments.md) — An employee can reschedule a visit without losing its connection to the booking.
- [RNT-01 · Availability](RNT-01-availability.md) — Staff can decide whether a specific physical suit is free for the requested period.
- [RNT-02 · Preparation](RNT-02-preparation.md) — Staff can see exactly what remains before a rental can leave the store.
- [RNT-03 · Handover and return](RNT-03-handover-and-return.md) — Staff can account for every item handed out and returned, including damaged or missing pieces.
- [OPS-01 · Laundry](OPS-01-laundry.md) — Staff can find a piece sent for cleaning and see when it is expected back.
- [OPS-02 · Tailoring](OPS-02-tailoring.md) — The workshop can follow an alteration from fitting notes through pickup.

## Stock and checkout

- [INV-01 · Catalog](INV-01-catalog.md) — A manager defines what the shop sells and rents, including sizes, colors and price types.
- [INV-02 · Stock](INV-02-stock.md) — Staff can explain the on-hand sale quantity of each variant at a branch.
- [INV-03 · Rental assets](INV-03-rental-assets.md) — A manager can trace the life of one physical rental item.
- [INV-04 · Selection and scanning](INV-04-selection-and-scanning.md) — The cashier can choose the correct product or individual suit quickly.
- [POS-01 · كاشير · Checkout](POS-01-checkout.md) — The cashier can finalize a sale or rental without re-entering a customer's booking or advance.
- [POS-02 · Invoices](POS-02-invoices.md) — Staff can find and share an accurate invoice while retaining the original paper reference.
- [PAY-01 · Payments](PAY-01-payments.md) — An employee can record money received or refunded once and explain how it was allocated.
- [SUP-01 · Suppliers](SUP-01-suppliers.md) — A purchasing employee can follow a supplier order through receiving and settlement.

## Finance and management

- [FIN-01 · Daily cashbox](FIN-01-daily-cashbox.md) — A cashier can reconcile physical cash at closing and distinguish other payment methods.
- [FIN-02 · Financial controls](FIN-02-financial-controls.md) — An authorized manager can explain an error and its correction without erasing the original transaction.
- [HR-01 · Payroll](HR-01-payroll.md) — A manager can explain an employee’s pay for a period and see prior payments.
- [REP-01 · Dashboard](REP-01-dashboard.md) — An owner can see branch performance and exceptions at a glance.
- [REP-02 · Reports](REP-02-reports.md) — An owner can compare business performance and trace a reported figure to its source.

## Integrations and operations

- [MSG-01 · WhatsApp](MSG-01-whatsapp.md) — Staff can share a relevant document or prepared message with the intended customer.
- [SYN-01 · Offline work](SYN-01-offline-work.md) — An employee can keep working during a connection outage and see what is saved locally.
- [SYN-02 · Synchronization](SYN-02-synchronization.md) — An employee can tell whether a local change reached the server and recover from failures.
- [MIG-01 · AppSheet](MIG-01-appsheet.md) — The store can move its AppSheet records without inventing historical facts or recharging customers.
- [OPS-03 · Backup and handover](OPS-03-backup-and-handover.md) — The customer can recover business data and understand how to operate the delivered system.
