# Phase 4 · Customers and inventory implementation plan

- **State** — Approved by owner (2027-01-02); implementation starting with Slice 4a
- **Briefs** — [CRM-01](../features/CRM-01-customers.md), [HOME-01](../features/HOME-01-product-grid.md), [INV-01](../features/INV-01-catalog.md), [INV-02](../features/INV-02-stock.md), [INV-03](../features/INV-03-rental-assets.md), [UX-02](../features/UX-02-interface.md)
- **Approval evidence** — Owner chat approval (2027-01-02): approved the Phase 4 plan and requested a separate written plan file.

## Scope

- **Slice 4a — `product_colors`, catalog read/update/archive layer, local starter seed, and live Drift `HOME-01` & Details**
  - Add minimal synced `product_colors` table (`id`, `org_id`, `name`, `name_search`, optional `code`, plus `TenantSyncColumns`) in Drift (`schemaVersion` 4 → 5) and Supabase (`0008_product_colors.sql` with RLS, `upsert_product_color` RPC, `pull_changes` inclusion, and `authenticated`/`service_role` grants).
  - Add pure-Dart default image resolver (`category.codePrefix` + normalized color/code → existing `assets/demo/products/` bundled images).
  - Add single-method catalog UseCases: `listCategories`, `listColors`, `createColor`, `listVariantCards` (with derived `available` unit count for active branch), `getVariantDetails` (product, variant, category, units, attachment), `updateProduct`, `archiveProduct`, `updateVariant`, `archiveVariant`, `getUnitMovements`.
  - Add idempotent local-first starter catalog seed running through normal UseCases/outbox (categories, colors, products, variants, sample barcoded units) so items appear immediately in Drift and sync to Supabase on **Sync Now**.
  - Wire `HomeScreen` and `ProductDetailsScreen` to Drift via `CatalogBrowserCubit` / `ProductDetailsCubit` (sealed states, shimmer loading, empty/error states, search/category/size/rental filters, unit codes on Details) and feature-scoped `catalog_error_mapper.dart`.
- **Slice 4b — Shared photo capture/pick/crop + Backblaze B2 queue wiring**
  - Add `image_picker` (Android camera/gallery), `file_picker` (Windows/Linux), `crop_your_image` (pure-Flutter manual crop; mandatory ISO ID-1 crop for IDs, `4:5` / `1:1` for products), and `image` (cross-platform resize/compress in `Isolate.run`).
  - Add narrow `MediaCaptureService` interface + impl in `lib/core/storage/` persisting compressed files in app-owned storage and inserting `attachments` + `local_attachment_files` via `RecordAttachmentUseCase` (reusing `AttachmentSyncService` and existing `storage-presign` Edge Function).
- **Slice 4c — Inventory / Catalog management UI (`INV-01`–`INV-03`) + Option A navigation**
  - Add dedicated sidebar entries **العملاء** (`customers`) and **المخزون** (`inventory`) in `AppDestination` / `AppRoutes` with clean compact navigation/More grouping.
  - Manage categories, create/edit/archive products & variants (price edits gated by `can_edit_prices`), searchable color dropdown with inline **Add new color** saving to `product_colors`, per-variant photo pick/capture/crop (falling back to bundled category+color default image), batch physical unit creation (manual/keyboard-wedge text or auto-barcode `{CAT}-{VARIANT}{DD}{SSSSS}`), unit status changes + movement history, and low-stock badge comparing active branch `available` count to `product_variants.low_stock_threshold`.
- **Slice 4d — Customers UI (`CRM-01`)**
  - Directory + instant phone/name lookup with duplicate-phone warning (select existing or create separate profile).
  - Create/edit/archive customer form: required **name** + **primary phone**, optional **secondary phone**, notes, measurements, promo consent, and optional **front + back ID** photo slots (gated by `can_view_customer_ids`).
  - Feature-scoped `customers_error_mapper.dart` + AR/EN ARB strings.

### Explicit exclusions

- `INV-04` Cashier product picker live Drift wiring (deferred to Phase 5; `demoCatalog` remains untouched for Cashier preview until then).
- Android camera barcode/QR scanning (deferred to a later phase).
- Booking/order/checkout entry (`BKG-01`, `POS-01`), customer account balances/ledger (`CRM-02`), interbranch stock transfers, dynamic category field-builder UI, and hex color picker UI.

## Overlapping tasks

Primary IDs: `HOME-01`, `INV-01`, `INV-02`, `INV-03`, `CRM-01`, with shell nav addition owned by `UX-02`. Boundaries follow [OVERLAPS.md](../features/OVERLAPS.md).

| Action or shared file | Owner of the rule or write | Consumers | Existing work or prerequisite | Allowed edit and order | Integration check |
| --- | --- | --- | --- | --- | --- |
| `product_colors` table, sync & RPC | `INV-01` | `HOME-01`, `INV-04` (Phase 5) | Drift `v4`, Supabase `0001..0007` | Slice 4a (`Drift v5`, `0008_product_colors.sql`, `sync_constants.dart`) | New color added offline appears in dropdown and syncs once via `upsert_product_color` |
| Variant catalog browsing & unit counts | `INV-01` / `INV-02` | `HOME-01` | Slice 2 catalog layer | Slice 4a adds read/update/archive UseCases | Active branch `available` count matches `physical_units` rows |
| `MediaCaptureService` & `attachments` queue | `SYN-02` / `core/storage` | `INV-01` (variant photos), `CRM-01` (ID front/back) | Slice 4b `storage-presign`, `RecordAttachmentUseCase` | Slice 4b before 4c/4d photo UI | Variant photo uploads to `five-star-files`; customer ID uploads to `five-star-ids` gated by `can_view_customer_ids` |
| Sidebar & routes (`العملاء`, `المخزون`) | `UX-02` | `INV-01`, `CRM-01` | `AppDestination`, `AppRoutes`, `app_router.dart` | Slice 4c/4d add destinations & routes | Both compact & wide layouts reach Customers & Inventory preserving state across resize |

## Proposed changes

| File or area | Reason | Scope and consumers | Risk and recovery |
| --- | --- | --- | --- |
| `lib/core/database/tables/catalog_tables.dart`, `app_database.dart`, `app_database.g.dart` | Add minimal `product_colors` table (`v4 → v5`) | Catalog & sync | Purely additive `createTable`; existing tables untouched |
| `supabase/migrations/0008_product_colors.sql` | Remote `product_colors` table, RLS, `upsert_product_color`, `pull_changes`, grants | Live sync | Apply in Supabase before **Sync Now**; outbox retries safely if missing |
| `lib/core/sync/sync_constants.dart`, `lib/features/sync/` | Register `product_colors` in `SyncEntity`, `SyncRpcNames`, `SyncTableNames.pullOrder` | Push & pull sync | Put `product_colors` before `product_variants` in `pullOrder` |
| `lib/features/catalog/` | Read/update/archive UseCases, `CatalogBrowserCubit`, `ProductDetailsCubit`, default image resolver, starter seed, inventory UI, `catalog_error_mapper.dart` | `HOME-01`, `INV-01`–`INV-03` | Keep `demoCatalog` intact for Cashier preview until Phase 5 |
| `lib/features/home/presentation/` | Wire `HomeScreen` and `ProductDetailsScreen` to Drift Cubits | `HOME-01` | Handle loading (shimmer), empty (with seed action), and error states |
| `lib/core/storage/` + `pubspec.yaml` (Slice 4b) | Cross-platform pick/capture/crop/compress pipeline | `INV-01`, `CRM-01` | Pure-Dart `image` inside `Isolate.run` avoids Windows/Linux native issues |
| `lib/features/customers/` (Slice 4d) | Directory, phone lookup, duplicate warning, optional 2nd phone, front/back ID slots, `customers_error_mapper.dart` | `CRM-01` | Gate ID photo preview/upload with `can_view_customer_ids` |
| `lib/app/navigation/`, `lib/app/router/`, `lib/app/shell/`, `lib/l10n/` | Option A sidebar entries + AR/EN localization | Shell, all Phase 4 UI | Test resize between compact & wide (`720.0`) |

## Sequence

1. **Slice 4a** — `product_colors` Drift `v5` + `0008_product_colors.sql` + sync wiring + catalog read/update/archive UseCases + default image resolver + idempotent local starter seed + live `HomeScreen` & `ProductDetailsScreen` + unit/DB/Cubit tests.
2. **Owner checkpoint (Windows/Linux)** — Apply `0008_product_colors.sql` in Supabase, run app, trigger starter seed locally, run **Sync Now**, verify Home/Details & remote sync.
3. **Slice 4b** — Photo capture/pick/crop/compress service + tests (using existing `attachments` queue & `storage-presign`).
4. **Slice 4c** — Option A navigation + Inventory / Catalog management UI (searchable color dropdown + add color, variant photos, batch unit barcodes, status changes, history) + Windows review.
5. **Slice 4d** — Customers UI (phone lookup, duplicate warning, optional 2nd phone, optional front/back ID slots) + Windows review.
6. **Android review** — Owner verifies camera capture (variant photos & ID front/back), touch targets, Back, rotation, safe areas, and offline behavior across Phase 4 screens.

## Verification

| Acceptance ID | Test or command | Platform, locale, density and connectivity | Expected result |
| --- | --- | --- | --- |
| AC1 | Drift `v4 → v5` migration test | Automated (`flutter test`) | Upgrades cleanly and creates `product_colors` with unique `(org_id, name_search)` |
| AC2 | `product_colors` DAO/UseCase/outbox test | Automated (`flutter test`) | Creates/lists colors and enqueues `upsert_product_color` |
| AC3 | Default variant image resolver test | Automated (`flutter test`) | Maps category + color (AR/EN/code) to bundled `assets/demo/products/` assets |
| AC4 | Starter seed idempotency test | Automated (`flutter test`) | Running twice inserts starter catalog & outbox ops exactly once |
| AC5 | Catalog/Home Cubit & error-mapper tests | Automated (`flutter test`), AR & EN | Loading shimmer → ready/empty/error sealed states; localized `catalogError*` messages |
| AC6 | Static checks | `flutter gen-l10n`, `flutter analyze`, `flutter test` | Zero analyzer errors and all tests passing |
| AC7 | Owner live check (Windows/Linux then Android) | AR/RTL & EN/LTR, 3 densities, online & offline, resize down to 320px/380px | Seed syncs to Supabase, colors/photos/units/customers persist offline & sync cleanly, `can_view_customer_ids` enforced |

## Approval notes

Approved by the owner on 2027-01-02. Implementation proceeds slice by slice (starting with Slice 4a). App build/launch/device verification remains with the owner; commits require explicit owner authorization per action.

