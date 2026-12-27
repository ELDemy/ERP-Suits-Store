# Feature matrix

This is the product backlog. **Planned** means agreed product direction or part of the Complete ERP proposal. It does not authorize implementation or imply completion. **Confirm** identifies proposed options that still need a product decision. **Later** preserves commercial ideas for future discussion. For actual delivery see [progress](../planning/PROGRESS.md).

Both platforms are in scope for every planned workflow unless a device capability is specified. Each ID can be split into smaller reviewed tasks.

## Foundation and access

| ID | Scope | Planned capabilities |
| --- | --- | --- |
| SYS-01 | [Organizations](../features/SYS-01-organizations.md) | Separate business data, configurable name, logo, palette, settings, currency, locale, invoice identity and feature availability. Five Star is the first configuration. |
| SYS-02 | [Branches](../features/SYS-02-branches.md) | Add and manage branches, staff assignments, active branch, branch stock, cashbox and transaction history. Owner comparison and combined totals. |
| ACC-01 | [Authentication](../features/ACC-01-authentication.md) | Individual sign-in, sign-out, password recovery, session handling and active employee context. |
| ACC-02 | [Employees and permissions](../features/ACC-02-employees-and-permissions.md) | Create, edit, activate and deactivate staff. Four starting roles, employee overrides, branch access, screen and action permissions, discount controls and activity history. |
| UX-01 | [Languages](../features/UX-01-languages.md) | Arabic-first RTL, English LTR, language switching, Western digits in both, localized dates, times, EGP, measurements, identifiers and PDFs. |
| UX-02 | [Interface](../features/UX-02-interface.md) | Configurable branding, light theme, collapsible desktop sidebar with a top tab bar for related screens, compact branded app bar, bottom navigation and More menu, accessible transitions and screen-specific loading shimmers, reusable controls, component playground, keyboard and touch access, resizable windows, saved display density. |
| SYS-03 | [Settings](../features/SYS-03-settings.md) | Personal preferences, restore hidden warnings, organization and branch configuration, permission-aware settings. |

## Daily work and booking

| ID | Scope | Planned capabilities |
| --- | --- | --- |
| HOME-01 | [Product grid](../features/HOME-01-product-grid.md) | Browse products with search, one horizontally scrolling row of category and rental chips, a multi-select category and size dialog, and dedicated product details. |
| DAY-01 | [Appointments](../features/DAY-01-today.md) | Dedicated المواعيد sidebar entry. Stack five independently collapsible groups on one scrollable page for fittings, deliveries to customers, returns from customers, laundry and tailoring. Select a day from the date above the list or move one day backward or forward. Laundry and tailoring each have independently collapsible send and receive subsections. Show overdue work, Needs Attention, completed visibility and links to the source records. |
| DAY-02 | [Alerts](../features/DAY-02-alerts.md) | Upcoming and missed appointments, preparation delays, late returns, unfinished laundry and tailoring. In-app alerts and Android push including when closed. |
| CRM-01 | [Customers](../features/CRM-01-customers.md) | Phone lookup, name, primary and secondary numbers, notes, documents, photos, measurements, consent, appointments and purchase, rental and payment histories. |
| CRM-02 | [Customer accounts](../features/CRM-02-customer-accounts.md) | Balances, outstanding amounts, partial collections and detailed account statements. |
| BKG-01 | [Booking entry](../features/BKG-01-booking-entry.md) | Sale or rental, customer, branch, staff, booking date, multiple products and accessories, sizes, notes, optional fitting, delivery and applicable return dates, optional times, price, discount, advance, balance, payment method and invoice attachment. |
| BKG-02 | [Booking profile](../features/BKG-02-booking-profile.md) | Scheduled and actual times, stage history, staff, notes, photos and stage-specific inputs. Record collections at handover. Track readiness separately from payment. |
| BKG-03 | [Booking schedules](../features/BKG-03-appointments.md) | Schedule, view and reschedule fittings, handovers and returns. Date-only and timed records. Track misses, completion and cancellation. |
| RNT-01 | [Availability](../features/RNT-01-availability.md) | Individual rental calendar, date search, reservations, overlap prevention using known records, offline warnings and conflict review. |
| RNT-02 | [Preparation](../features/RNT-02-preparation.md) | Piece and accessory checklists, workshop and laundry progress, readiness and staff responsibility. |
| RNT-03 | [Handover and return](../features/RNT-03-handover-and-return.md) | Handover checklist, responsible employees, due dates, overdue items, return inspection, missing pieces, damage, security deposits, deposit refunds, closure and cancellation. |
| OPS-01 | [Laundry](../features/OPS-01-laundry.md) | Send, receive, staff, dates, expected return, delays and item cleaning history. |
| OPS-02 | [Tailoring](../features/OPS-02-tailoring.md) | Customer and order links, measurements, alterations, assigned work, due dates, progress, cost, payments, balance and pickup. |

## Stock and checkout

| ID | Scope | Planned capabilities |
| --- | --- | --- |
| INV-01 | [Catalog](../features/INV-01-catalog.md) | Categories, brands, colors, sizes, variants, codes, photos, purchase, wholesale, sale and rental prices. Suits, shoes, shirts, ties, belts and other accessories. |
| INV-02 | [Stock](../features/INV-02-stock.md) | Branch-level physical unit tracking where every unit (sale, rental and accessories) has its own unique barcode-format code, plus receipts, movements, adjustments, derived variant counts and low-stock alerts. |
| INV-03 | [Rental assets](../features/INV-03-rental-assets.md) | Unique code, location, holder, condition, due date, next availability, cleaning, alterations, rental count, history and revenue per piece. |
| INV-04 | [Selection and scanning](../features/INV-04-selection-and-scanning.md) | Search and select products and pieces. The Cashier picker supports multiple categories and sizes. Android camera barcode and QR lookup with code, photo and prices. |
| POS-01 | [كاشير · Checkout](../features/POS-01-checkout.md) | Dedicated search and selection screen from كاشير, sale and rental cart, quantities, authorized discounts, partial payments, amounts outstanding and stock movement. |
| POS-02 | [Invoices](../features/POS-02-invoices.md) | Automatic numbering, search by number or customer, PDF generation, Arabic rendering and sharing. Retain photographed invoices and original references. |
| PAY-01 | [Payments](../features/PAY-01-payments.md) | Record cash, Vodafone Cash, InstaPay and bank payments, advances, allocations, partial collections and remaining balances. Recording a method does not imply processing transfers through its provider. |
| SUP-01 | [Suppliers](../features/SUP-01-suppliers.md) | Supplier profiles, purchase invoices, receiving, quantities, costs, payments, statements and balances. |

## Finance and management

| ID | Scope | Planned capabilities |
| --- | --- | --- |
| FIN-01 | [Daily cashbox](../features/FIN-01-daily-cashbox.md) | Opening balance, receipts, store expenses, deposits, withdrawals, payment method totals, expected and actual cash and closing differences. |
| FIN-02 | [Financial controls](../features/FIN-02-financial-controls.md) | Income, expenses, customer receivables, supplier payables, reconciliation, traceable corrections with original entry, reason, branch, employee and time. |
| HR-01 | [Payroll](../features/HR-01-payroll.md) | Salary history, sale and rental commissions, deductions, prior payments, amounts due and payments. |
| REP-01 | [Dashboard](../features/REP-01-dashboard.md) | Daily and monthly sales and rental revenue, counts, employee activity, stock, overdue work, pending tasks and balances under permissions. |
| REP-02 | [Reports](../features/REP-02-reports.md) | Date range and branch views, combined totals, estimated profit by item or category using recorded cost, expenses, cash flow, inventory, customer and supplier balances, best sellers, most rented pieces, top customers and employee performance. |

## Integrations and operations

| ID | Scope | Planned capabilities |
| --- | --- | --- |
| MSG-01 | [WhatsApp](../features/MSG-01-whatsapp.md) | Share invoice PDFs, prepared reminders for fittings, pickup, returns and overdue balances. Review promotions for consenting customers and send individually. |
| SYN-01 | [Offline work](../features/SYN-01-offline-work.md) | Cached records and reports, local entry of customers, bookings, rental confirmations, sales, cash payments, stage changes, checklists and attachments. Persistent offline state and suppressible warning. |
| SYN-02 | [Synchronization](../features/SYN-02-synchronization.md) | Automatic retry, manual sync, last successful sync, queued records and photos, failures, duplicate detection, conflict reporting and recovery after restart. |
| MIG-01 | [AppSheet](../features/MIG-01-appsheet.md) | Map old customers, invoices, rentals, appointments, notes, employees, branches and available photos. Trial import, exceptions, reconciliation and acceptance before cutover. |
| OPS-03 | [Backup and handover](../features/OPS-03-backup-and-handover.md) | Scheduled database backups, separate file backups, export, tested restoration, schema guide, recovery instructions, deployment, customer-controlled access to records and handover. |

## Options awaiting agreement

| Status | Related IDs | Decision needed |
| --- | --- | --- |
| Confirm | INV-04 | Windows scanner hardware and exact product picker. (Interbranch transfers excluded.) |
| Confirm | POS-01, POS-02, SUP-01 | Sale returns and refunds, purchase returns, receipt printer and paper formats. Rental returns and deposit refunds are already planned. |
| Confirm | HR-01, REP-02 | Bonuses, payroll advances, stock valuation method and which reports export to PDF or spreadsheets. |
| Confirm | UX-02, SYS-01 | Exact shortcuts, resizable split panels, per-organization invoice designer, shared installation versus branded builds and deployment model. |
| Later | SYS-01, UX-02 | Subscription billing, license administration and a full dark theme. |

Confirm any newly discovered requirement before adding it to planned scope. Keep the [open policies](BUSINESS_RULES.md) with the affected workflow.
