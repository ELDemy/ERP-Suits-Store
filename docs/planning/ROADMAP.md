# Proposed delivery order

The [feature matrix](../product/FEATURE_MATRIX.md) owns scope. These phases organize dependencies. They do not grant approval, set deadlines or authorize work on several features at once. Discuss each feature first and finish its Windows and Android versions before progressing.

| Phase | Focus | Demonstration or decision |
| --- | --- | --- |
| 0 | Requirements and project rules | Reconcile known workflows. Confirm each upcoming slice with the owner. |
| 1 | [App foundation](../plans/phase-1-foundation.md) *(Temporarily completed)* | Startup, DI, routing, configuration, localization and tests verified (`flutter test test/widget_test.dart` 16/16 passed). Marked **temporarily completed** by owner — return later for enhancements and full Windows/Android polish. |
| 2 | Design system *(Temporarily completed)* | Typed `BrandConfig`, `ThemeExtension`s, `DisplayDensity` (`shared_preferences`), 10 shared controls, prefix/suffix icon rules, whole-pound EGP formatting, RTL field direction, wide leading Back button, panel scroll padding, `kDebugMode` `/more/playground`, and tests verified (`flutter analyze` no issues; `55/55` tests passed). Marked **temporarily completed** by owner — return later for enhancements and Android review. |
| 3 | **Database, business logic & offline foundation (Active)** | Slice 1 verified (`26/26` core tests) and **Slice 2 verified** (Pragmatic Clean Architecture across 7 features, `@DriftAccessor` DAOs, 33 UseCases, `Result<T>` + `AppError` + localized mapper, `71/71` tests passed, `flutter analyze` no issues). Next: **Slice 3 (Supabase SQL migrations/RPCs)** after barcode uniqueness confirmation. |
| 4 | Customers and inventory | Phone lookup, searchable and filterable Home grid, product and variant selection, and individually barcoded units. Followed by remaining Phase 1 shell review. |
| 5 | First booking workflow | Customer to booking, appointments, fitting, delivery and return. Demonstrate stage notes, invoice photo, basic collection, warnings and synchronization. |
| 6 | Checkout and rental operations | Complete POS, digital invoices, reservations, scanning, deposits, inspection, laundry and tailoring schedules in Appointments, and reminders. |
| 7 | Purchasing and finance | Suppliers, cash closing, corrections, statements, payroll and reports. |
| 8 | Integration and acceptance | WhatsApp, notification delivery, remaining device integrations and offline recovery drills. |
| 9 | Migration and launch | Trial import, reconciliation, signed-off cutover, backup restore test, deployment and handover. |

Test offline work, access boundaries and localized layouts as each feature lands. Final acceptance repeats those checks across workflows.
