# Proposed delivery order

The [feature matrix](../product/FEATURE_MATRIX.md) owns scope. These phases organize dependencies. They do not grant approval, set deadlines or authorize work on several features at once. Discuss each feature first and finish its Windows and Android versions before progressing.

| Phase | Focus | Demonstration or decision |
| --- | --- | --- |
| 0 | Requirements and project rules | Reconcile known workflows. Confirm each upcoming slice with the owner. |
| 1 | [App foundation](../plans/phase-1-foundation.md) | Startup, DI, routing, configuration, localization and tests. Review a fictional-data Windows shell with sidebar, top bar and product grid Home layout before Android. Start in Arabic each launch. |
| 2 | **Design system (Active)** | Lean milestone: typed `BrandConfig`, local per-device display density (44/56/68), core controls (buttons, text/phone/money/quantity fields, dialogs, sheets/side panels, status badges, empty/error/retry), baseline keyboard focus, and `kDebugMode` `/playground` screen linked from Settings. Defer `AppDataTable`, attachments, sync UI and hotkeys to owning phases. Review Windows first, then Android. |
| 3 | Organization, access and offline foundation | Sign in to an authorized branch. Demonstrate isolated local writes, retry, restart and sync with synthetic data before scaling to transactions. |
| 4 | Customers and inventory | Phone lookup, searchable and filterable Home grid, product and variant selection, and individually barcoded units. |
| 5 | First booking workflow | Customer to booking, appointments, fitting, delivery and return. Demonstrate stage notes, invoice photo, basic collection, warnings and synchronization. |
| 6 | Checkout and rental operations | Complete POS, digital invoices, reservations, scanning, deposits, inspection, laundry and tailoring schedules in Appointments, and reminders. |
| 7 | Purchasing and finance | Suppliers, cash closing, corrections, statements, payroll and reports. |
| 8 | Integration and acceptance | WhatsApp, notification delivery, remaining device integrations and offline recovery drills. |
| 9 | Migration and launch | Trial import, reconciliation, signed-off cutover, backup restore test, deployment and handover. |

Test offline work, access boundaries and localized layouts as each feature lands. Final acceptance repeats those checks across workflows.
