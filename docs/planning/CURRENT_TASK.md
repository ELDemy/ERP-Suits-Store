# Current task

**Active direction · Phase 3 · Slice 3 written (SQL migrations, RLS & RPCs) · awaiting owner review** — Slice 2 (Clean Architecture + DAOs + errors + DI modules + mapper refactor) is committed (`8efee43`, `df5bd80`). Slice 3 SQL migrations are ready under `supabase/migrations/` (`0001_core_schema.sql`, `0002_rls_and_storage.sql`, `0003_sync_rpcs.sql`) plus `supabase/README.md`. Barcode format & server uniqueness confirmed: **`{CAT}-{VARIANT}{DD}{SSSSS}`** (e.g., `SUIT-NV520200001`) with hard **`UNIQUE (org_id, barcode)`**.

- **Slice 3 delivered**: 22 synced tables + server-only `org_sync_counters` / `processed_operations`, composite tenant FKs, RLS + Storage policies (RPC-only writes), `register_device` (`00..99`), `pull_changes` (`FOR SHARE`), `detect_unit_conflicts`, and all 20 RPCs matching `SyncRpcNames`. Updated `formatAutoBarcode`, `LocalSequenceService`, and tests.
- **Note for Slice 4 (`supabase_flutter` + live sync engine)**: extend `create_order` payload in `order_mapper.dart` to include the full `lines` JSON array expected by `create_order(...)` RPC.
- **Slice 2 delivered**: `lib/core/errors/` (`app_error.dart`, `result.dart`, `error_handler.dart`), `lib/shared/errors/error_mapper.dart`, `lib/core/database/transaction_runner.dart`, `lib/core/sync/` (`ActingContext`, `OutboxWriter`, `OutboxEligibility`, `LocalSequenceService`, `sync_constants.dart`), `lib/core/di/modules/` (6 modules), 7 `@DriftAccessor` DAOs registered in `AppDatabase`, 7 feature `domain/` + `data/` layers with `*Params`, separate interface/impl files, bidirectional mappers, and **33 single-method UseCases**.
- **Phase 3 Slice 1 confirmed decisions**: no same-day rental turnaround (`<=` inclusive overlap); separate `refund` kind with `amount > 0` for customer refunds; `is_reversal` + `reverses_payment_id` with `amount > 0` for data-entry mistakes; dynamic handover warning (no stored column on `order_lines`); local Drift first.
- **Temporarily completed · Phase 2 · Design system** — Implemented & verified (`flutter gen-l10n`, `flutter analyze` no issues; `16/16` design system tests + `16/16` widget tests passed). Confirmed rules added during review: all text fields follow app RTL/LTR directionality; passive field-identity icons in `prefixIcon`, units/actions/status in `suffixIcon`; EGP displays whole pounds by default (piastres only on discounts producing fractional pounds); Egyptian mobile validation helper (`^01\d{9}$`); wide `BackButton` placed at leading start edge beside title; vertical panel padding with `ClipRect`. Revisit later for enhancements & Android review.
- **Temporarily completed · Phase 1 · App foundation & preview shell** — Implemented & verified (`flutter test test/widget_test.dart` 16/16 passed). Revisit later for enhancements & remaining UI polish.
- **Presentation & Cubit rules applied** — Presentation-layer files aim for ~100–150 lines (flexible guideline, not a hard cap) with components extracted under `components/`, `StatelessWidget` classes replacing widget helper functions, `compact/` & `wide/` folders only when layouts diverge across `compactWidth` (`720.0`), and feature/async Cubits in dedicated `cubit/` folders emitting sealed `<Name>State` hierarchies (single-value synchronous preference Cubits like `LocaleCubit` and `DisplayDensityCubit` emit `Locale` / `DisplayDensity` directly).

---

## Deferred until after Phase 4 · Remaining Phase 1 review

**Moved by owner decision (was Windows review pending)** — The shared [compact header](../features/UX-02-interface.md), [appointment date selection](../features/DAY-01-today.md), [scrolling chips](../features/HOME-01-product-grid.md) and [motion and loading](../design/DESIGN_SYSTEM.md#motion-and-loading) are implemented. Automated tests passed (`flutter test test/widget_test.dart` 16/16). Visual/interactive Windows and Android review is deferred until after Phase 4.

**Review checks** — Resize through 720 down to 320 and 380 logical pixels. In both languages check the raised compact logo on the left, the branch name alone on Home, page title and nested Back on the right, inline Home search, centered appointment date controls and the Cashier button above the cart. Verify large text, drafts and the wide sidebar banner after resize. Drag to the last chip in Home and Cashier, apply and clear filters, then test rapid changes with reduced motion. Tap the appointment date, cancel, choose a populated and an empty day, move to each date limit and check collapsed groups. Verify real loading with the delayed widget fixture. Ready demo records display immediately. Android touch, keyboard, Back, rotation and safe areas follow owner confirmation on Windows.

**Catalog outline review** — Check the restored light outlines on idle search, chips and the filter button in Home and the Cashier picker. Compare with keyboard focus and selected filters.

**Windows review pending** — [Navigation and readability](../plans/phase-1-navigation-readability.md) is ready for [owner checks](../reports/phase-1-navigation-readability.md). Check the gold selection in the sidebar and a narrow Windows window. Open المزيد → الإعدادات, switch language, use Back and check search and Cashier selections after resize. Review Android after Windows.

**Catalog preview** — The [Windows catalog](../plans/phase-1-catalog-preview.md) has twelve fictional products and quick multi-select category chips alongside إيجار in Home and Cashier. Owner verification is pending. Review the Arabic grid at the proposal window size, chip and dialog selections, code copying and Cashier selection retention.

**Checkpoint** — The [approved interface review](../plans/phase-1-interface-review.md) is implemented for Windows review. The [handoff](../reports/phase-1-interface-review.md) covers static checks and the owner's runtime checks.

**Owner review** — Check language switching in Settings, the wide preview flag, panel margins, text selection and product card interactions. Try multiple categories and sizes in both Home and the Cashier picker. Collapse each of the five daily groups and each إرسال and استلام subsection under المغسلة and الخياط independently. Windows review comes before Android adaptation.

**Active work** — [Phase 1 foundation and Home shell](../plans/phase-1-foundation.md). Keep current IDs during development and use Arabic on each fresh launch. First review uses fictional data in the Windows shell for the client proposal.

Home is the [product grid](../features/HOME-01-product-grid.md). Use كاشير and a dedicated [المواعيد](../features/DAY-01-today.md) sidebar entry with five stacked groups. Group related screens in a local top tab bar.

During the owner review, exercise the catalog and dedicated product details, date selection under المواعيد, laundry and tailoring send and receive subsections, and the separate product picker in كاشير. Review Windows first, then Android and its compact navigation.
