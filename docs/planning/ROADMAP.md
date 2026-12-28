# Proposed delivery order

The [feature matrix](../product/FEATURE_MATRIX.md) owns scope. These phases organize dependencies. They do not grant approval, set deadlines or authorize work on several features at once. Discuss each feature first and finish its Windows and Android versions before progressing.

| Phase | Focus | Demonstration or decision |
| --- | --- | --- |
| 0 | Requirements and project rules | Reconcile known workflows. Confirm each upcoming slice with the owner. |
| 1 | [App foundation](../plans/phase-1-foundation.md) | Startup, DI, routing, configuration, localization and tests. Review a fictional-data Windows shell with sidebar, top bar and product grid Home layout before Android. Start in Arabic each launch. |
| 2 | Design system *(Postponed)* | Lean scope preserved in [DESIGN_SYSTEM.md](../design/DESIGN_SYSTEM.md) and [COMPONENT_CATALOG.md](../design/COMPONENT_CATALOG.md). Postponed by owner to prioritize database and business logic first. |
| 3 | **Database, business logic & offline foundation (Active)** | Local Drift schema (v2 draft), core domain rules (money, availability/conflicts, handover gate, ID/barcode/invoice formats, Arabic normalization), repositories, outbox foundation, and Supabase SQL migrations/RPCs. Review Windows first, then Android. |
| 4 | Customers and inventory | Phone lookup, searchable and filterable Home grid, product and variant selection, and individually barcoded units. |
| 5 | First booking workflow | Customer to booking, appointments, fitting, delivery and return. Demonstrate stage notes, invoice photo, basic collection, warnings and synchronization. |
| 6 | Checkout and rental operations | Complete POS, digital invoices, reservations, scanning, deposits, inspection, laundry and tailoring schedules in Appointments, and reminders. |
| 7 | Purchasing and finance | Suppliers, cash closing, corrections, statements, payroll and reports. |
| 8 | Integration and acceptance | WhatsApp, notification delivery, remaining device integrations and offline recovery drills. |
| 9 | Migration and launch | Trial import, reconciliation, signed-off cutover, backup restore test, deployment and handover. |

Test offline work, access boundaries and localized layouts as each feature lands. Final acceptance repeats those checks across workflows.
