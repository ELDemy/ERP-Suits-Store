# Proposed delivery order

The [feature matrix](../product/FEATURE_MATRIX.md) owns scope. These phases organize dependencies. They do not grant approval, set deadlines or authorize work on several features at once. Discuss each feature first and finish its Windows and Android versions before progressing.

| Phase | Focus | Demonstration or decision |
| --- | --- | --- |
| 0 | Requirements and project rules | Reconcile known workflows. Confirm each upcoming slice with the owner. |
| 1 | [App foundation](../plans/phase-1-foundation.md) *(Temporarily completed)* | Startup, DI, routing, configuration, localization and tests verified (`flutter test test/widget_test.dart` 16/16 passed). Marked **temporarily completed** by owner — return later for enhancements and full Windows/Android polish. |
| 2 | Design system *(Temporarily completed)* | Typed `BrandConfig`, `ThemeExtension`s, `DisplayDensity` (`shared_preferences`), 10 shared controls, prefix/suffix icon rules, whole-pound EGP formatting, RTL field direction, wide leading Back button, panel scroll padding, `kDebugMode` `/more/playground`, and tests verified (`flutter analyze` no issues; `55/55` tests passed). Marked **temporarily completed** by owner — return later for enhancements and Android review. |
| 3 | Database, business logic & offline foundation *(Linux live checks verified; offline sign-in & Android deferred)* | Slice 1 verified, Slice 2 committed (`8efee43`, `df5bd80`), Slice 3 live in Supabase (`0001..0007` + seed, Owner username), Slices 4a & 4b unit-tested & all Edge Functions live (`storage-presign`, `username-login`, `admin-reset-staff-password`), password-only auth (`ACC-01`) + offline verifier + Drift `v4` (`ee42416`), feature-scoped error mappers (`a759d1d`). **Linux online sign-in, wrong password, session persistence, device registration & manual sync verified by owner**; offline sign-in & Android review deferred. |
| 4 | **Customers and inventory (Active — awaiting plan approval)** | Minimal synced `product_colors`, Drift-backed Home & Details (`HOME-01`), catalog/unit management (`INV-01`–`INV-03`) with per-variant photos (B2 + bundled category+color defaults) and local-first seed synced via outbox, customers (`CRM-01`) with optional 2nd phone and optional front/back ID photos (`five-star-ids`), and Option A sidebar entries. Cashier picker (`INV-04`) live wiring deferred to Phase 5; camera scanning deferred. Followed by remaining Phase 1 shell review. |
| 5 | First booking workflow | Customer to booking, appointments, fitting, delivery and return. Demonstrate stage notes, invoice photo, basic collection, warnings and synchronization. |
| 6 | Checkout and rental operations | Complete POS, digital invoices, reservations, scanning, deposits, inspection, laundry and tailoring schedules in Appointments, and reminders. |
| 7 | Purchasing and finance | Suppliers, cash closing, corrections, statements, payroll and reports. |
| 8 | Integration and acceptance | WhatsApp, notification delivery, remaining device integrations and offline recovery drills. |
| 9 | Migration and launch | Trial import, reconciliation, signed-off cutover, backup restore test, deployment and handover. |

Test offline work, access boundaries and localized layouts as each feature lands. Final acceptance repeats those checks across workflows.
