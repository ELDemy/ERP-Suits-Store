# Proposed Core Database Schema & Design Brief (v2 — Self-Contained)

> **Status:** Updated schema draft (**v2**) incorporating all confirmed owner decisions and accepted review fixes — **not approved for migrations or code yet.**
> This file is **100% self-contained** — copy and paste it directly into another AI for review or implementation planning.
> For the full column-by-column guide and rationale for all 28 tables, see [DATABASE_TABLES_REFERENCE.md](DATABASE_TABLES_REFERENCE.md).

---

## 1. Project Context & Constraints

- **Product:** Offline-first, multi-organization ERP for **men's suits & formalwear retail/rental stores** (Five Star is the first customer).
- **Platforms:** Flutter for **Windows** (desktop-first) and **Android** (touch/mobile).
- **Stack:** Flutter + `flutter_bloc` (Cubit) + `get_it` + `go_router`, **Drift (SQLite)** locally, **Supabase (Auth, PostgreSQL, Storage)** remotely.
- **Languages:** Arabic-first (RTL), English supported (LTR), **Western digits `0123456789` always** in both languages.
- **Offline-first mandate:** The **entire app must work fully offline** (creating customers, sales, rental bookings, service orders, payments, stage transitions, editing roles and prices, closing cashbox sessions, capturing photos).
- **Scale expectations (first customer):** A few branches, modest device count (< 10–20 devices org-wide), hundreds to low thousands of products/variants/units, tens to hundreds of orders/day. Designed cleanly for reuse by other suit stores (separate orgs).
- **Legacy migration context:** First customer currently uses AppSheet (183 completed rows observed: 162 rentals, 21 purchases; 20 purchases lacked fitting dates, 4 rentals lacked return dates; all schedule fields were date-only without clock times). That is why `paper_invoice_ref`, nullable `auth_user_id`, nullable dates, and separate `DATE` vs `TIME` columns exist.
- **Offline advisory warning:** When creating/changing a sale or rental offline with no locally known conflict, staff see a suppressible warning (scoped by device + org + employee, restorable in settings). Known conflicts, permission errors, and failed transactions are never suppressible.

---

## 2. All Confirmed Decisions (December 2026)

### Tenancy, Identity, Devices & Permissions
1. **Single-org employees:** Each employee belongs to **one organization only** (no multi-org employees).
2. **Branch & role assignment:** When creating an employee, admin selects **branch** and **employee type (role)**, automatically granting its permissions.
3. **Role-only UI in v1, overrides reserved:** v1 UI edits permissions on roles only (roles are **editable offline**). An optional `employee_permission_overrides` table is reserved in the schema.
4. **Explicit permissions:** `can_discount` (with optional `max_discount_percent` per role), `can_refund`, `can_cancel_order`, `can_resolve_conflicts` (default: Owner & Branch Manager), `can_approve_cash_difference` (default: Owner & Branch Manager).
5. **Actors & GUIDs:** Every record stores the employee who **performed** the operation (`created_by`, `updated_by`), NOT the session that happened to upload it. Employee IDs are **device-generated GUIDs/UUIDs** whether created online or offline.
6. **Decoupled offline auth:** First online login uses Supabase Auth (stores `refresh_token` in OS secure storage) and configures a local PIN stored **only as a salted slow hash** bound to `(employee_id, device_id)`. Daily unlock uses only the local PIN hash so expired/revoked cloud tokens never lock staff out offline.
7. **Org-wide sequential device numbers (independent of branch):** Remote `devices` table assigns each newly provisioned device a sequential `device_num` **unique per org** (not per branch). Kept permanently on that device regardless of who logs in or which branch is selected. Reinstalls or **restores from backup** allocate a new `device_num`.
8. **Deferred:** What happens on sync to actions performed offline by a disabled employee or revoked permission.

### Catalog, Physical Units & Barcodes
9. **Product → Variant → Physical Unit:**
   - Every product is **sellable by default**; `is_rentable = true` + `rental_price` enables renting too.
   - `purchase_price` is sent to all employees (**no cost-hiding / separate cost table**).
   - Products are **archived**, never hard-deleted.
   - **Accessories are also individually barcoded** (same unit model as suits — scan, manual entry, or auto-generate when adding N units).
   - Catalog shows **one card per variant** with available unit count; tapping shows available unit codes.
   - **No `variant.factory_barcode` column** — per-unit `barcode` on `physical_units` only.
10. **Suit composition:** Each suit is **one physical unit with one barcode**, plus a **piece checklist** (e.g., jacket, pants, vest) checked at handover and return. Standalone accessories are separate barcoded units on separate order lines.
11. **Barcode uniqueness & format:** Unique per organization during local entry (note for Phase 3 migrations: do **not** let a hard server `UNIQUE` constraint drop or reject an offline-synced duplicate — enforce via indexed lookup + conflict flag on sync). Auto-generated format: `{CAT}-{VARIANT}-{BRANCH}{DEVICE}-{SEQ}` using **unpadded** branch number and org-wide `device_num` concatenated without a separator (e.g., branch `1` + device `2` → `12`, branch `11` + device `10` → `1110`). Completely separate from `invoice_number`. If an edge-case concatenation collision ever occurs across offline devices, keep both records and flag a duplicate-barcode conflict for review.
12. **Category fields / extensibility:** Core filterable fields stay normal indexed SQL columns. Reserve `field_definitions_json` on `product_categories` and `custom_attributes_json` on `products`/`product_variants` (default `[]` / `{}`). **No dynamic field-builder UI in v1.**
13. **Interbranch transfers excluded:** Not needed.
14. **Unit status safety:** `physical_units.status` (`available`, `sold`, `retired`, `lost`, `damaged_out_of_service`) changes only through explicit actions, never via generic record edit.

### Orders, Bookings, Lifecycle, Availability & Conflicts
15. **Order types (strictly separated, immutable, no mixed lines):**
    - `'sale'` — retail sales (optional tailoring, fitting, pre-pickup wash, delivery; no customer return or post-return wash).
    - `'rental'` — suit/item rentals (full lifecycle with return & post-return wash).
    - `'service'` — walk-in customer tailoring/laundry jobs (billed through normal `orders` + `payments`; no duplicate `paid_amount` on `tailoring_jobs`).
    - A rental booking/invoice **cannot be converted to a sale invoice** (create a new sale invoice).
16. **Exact physical unit assigned at entry** for sales and rentals (`physical_unit_id` nullable only for `'service'` lines involving a customer's own garment).
17. **Simplified line stages:** `'booked'`, `'handed_over'`, `'returned'`, `'closed'`, `'cancelled'`. Tailoring, fitting, and washing are tracked by their own dates / linked jobs (one-way link from `tailoring_jobs`/`laundry_jobs` → `order_line_id`; no duplicate tailor/wash dates on `order_lines`). Order completes when all lines are `'closed'` or `'cancelled'`.
18. **Cancel rule:** Soft-cancel (`status = 'cancelled'`, `cancelled_at`, `cancelled_by`, required `cancel_reason`), allowed **before handover** with permission (`can_cancel_order` / `can_refund`), preserving original invoice/payment rows and recording returned money as a separate `refund` row.
19. **Availability blocking (`blocked_from`, `blocked_to`):**
    - **`blocked_from`:** earliest of `tailor_send_date`, `pre_wash_send_date`, and `handover_date`.
    - **`blocked_to`:** post-return wash return date (default: `return_due_date + 2 days`, using actual return/wash dates once known).
    - **Query-time overdue rule (not stored statically):** unreturned overdue rentals (`stage = 'handed_over'`, `return_done_at IS NULL`, `today > return_due_date`) are treated as blocked through at least `today + 2 days`.
    - **Damaged / missing piece:** `physical_units.status = 'damaged_out_of_service'` blocks all future dates until repaired.
    - **Cancelled lines** are excluded from overlap checks.
    - **No same-day rental turnaround:** Overlap check is inclusive (`<=`) — a new rental cannot start on the same date a previous rental's `blocked_to` ends.
20. **Offline conflicts — keep both, flag for review:** Reject known overlaps locally during booking entry. On sync, if two offline devices double-book, double-sell, or rent-and-sell the same unit concurrently, **keep both orders** (no server exclusion/unique constraint blocking inserts) and record one `unit_conflicts` row per pair of lines (`order_line_a_id < order_line_b_id`), closed when overlap disappears or resolved via `can_resolve_conflicts`.
21. **Partial rental returns & damage deductions:** Staff confirm each piece's state (`ok` / `missing` / `damaged`) with optional notes, enter `damage_fee` (can be more than or less than the deposit), and settle deposit deduction/refund/extra payment.
22. **Tailoring & laundry (no supplier accounts):** `order_line_id`, `physical_unit_id`, and `customer_id` are all nullable (supports order-linked, standalone store-owned unit maintenance with no customer payment, and walk-in customer garments billed via `'service'` orders).

### Handover Gate, Invoices, Customers, Payments & Cashbox
23. **Handover payment & deposit gate:**
    - A suit cannot be handed over until `balance <= 0` for the **entire order** (on multi-suit orders, whole order paid before any suit leaves) **AND** `deposit_held >= line.security_deposit` for that line.
    - An employee may change the deposit to `0` and hand over without one (record `deposit_changed_by`, `deposit_changed_at`).
    - Remaining price collection + deposit collection + handover can run as **one atomic operation**.
24. **Offline invoice numbers:** Compact fixed-width numeric **TEXT** string `{BB}{DDD}{SSSSSS}` (2-digit branch + **3-digit** org-wide device + 6-digit per-device sequence, e.g., `01002000142`, `UNIQUE (org_id, invoice_number)`). UUID is the real PK; `paper_invoice_ref` stays separate.
25. **Customers:** Require `name` + `primary_phone` (TEXT, preserves leading zeroes). **No hard `UNIQUE` constraint** on phone (warn on match).
26. **Money & tax:** Integer minor units (**piasters, `EGP × 100`** — `BIGINT` in PG, 64-bit `INTEGER` in SQLite). **No VAT/tax in v1.**
27. **Discounts:** Order-level only (fixed or percentage), storing `discount_type`, `discount_value`, exact `discount_amount`, and optional `discount_reason`.
28. **Payments & split methods:** Split methods allowed. Every payment links to an order (`order_id NOT NULL`; no unallocated wallet/credit in v1). Transfer `reference` optional. `cash_session_id` on **all** payments (drawer reconciliation counts only `method = 'cash'`).
29. **Security deposit accounting:** Separate `deposit_in` (not revenue), `damage_deduction` (recognizes revenue, non-cash), `deposit_refund` (cash OUT), and extra `payment` if `damage_fee > deposit`. Require `order_line_id` on `deposit_in`, `damage_deduction`, `deposit_refund`.
30. **Daily cashbox:** **One session per employee per shift**, offline close allowed, differences approved via `can_approve_cash_difference`.

### Sync, Soft-Deletes & Attachments
31. **No hard deletes:** Explicit statuses + `archived_at` soft-archive.
32. **Transactional ordered sync:**
    - Every write goes through a **PostgreSQL RPC** (`supabase.rpc(...)`) executing in a single ACID transaction with `processed_operations` idempotency.
    - **Unique `sync_seq` per mutated row** from a single locked counter row (`org_sync_counters`, `SELECT ... FOR UPDATE` on write, `SELECT ... FOR SHARE` when reading `up_to` at start of pull) so pagination never skips rows.
    - **Single `last_pulled_seq` cursor** (no per-branch cursors for now; saved **at the end** of pull; reset to `0` if device scope widens).
    - **Scoped pull:** Non-owner devices pull customers + shared reference tables (catalog, categories, variants, roles, permissions, org, branches) + current branch's data. Owner devices pull **all branches** and filter locally in Drift.
    - **Dependency-scoped failure holding:** Each outbox entry lists IDs it `writes` and `needs`. A failed entry holds back **only operations that depend on it** (transitively). Network errors stop and retry later.
    - **Last edit wins by raw client device `edited_at`** (no server time cap, no changed-field merging). Rejected older edits bump the stored row's `sync_seq` so the losing device pulls the winner back.
33. **Attachments:** Compress on capture, save locally in app-owned storage, sync DB metadata first, upload binaries in a separate retryable queue. Keep `local_path`, `upload_status`, `last_error` in a **device-only table** (`local_attachment_files`). See [ATTACHMENTS_AND_STORAGE.md](ATTACHMENTS_AND_STORAGE.md) for sensitive ID access notes, cropping/compression guidance, and Supabase Free vs. Pro sizing.

---

## 3. Shared Column Conventions (All Synced Tables)

| Column | PG Type | SQLite Type | Purpose |
| --- | --- | --- | --- |
| `id` | `UUID PK` | `TEXT PK` | Client-generated UUID (offline creation safe). |
| `org_id` | `UUID NOT NULL` | `TEXT NOT NULL` | Multi-tenant isolation key; used in **composite FKs `(org_id, target_id)`** in PostgreSQL. |
| `created_at` | `TIMESTAMPTZ NOT NULL` | `TEXT NOT NULL` | Original device creation time (ISO-8601 UTC). |
| `edited_at` | `TIMESTAMPTZ NOT NULL` | `TEXT NOT NULL` | Raw client device timestamp of last edit (drives LWW). |
| `archived_at` | `TIMESTAMPTZ NULL` | `TEXT NULL` | Soft-archive marker instead of `DELETE`. |
| `sync_seq` | `BIGINT NOT NULL` | `INTEGER NOT NULL` | **Unique per mutated row** from `org_sync_counters` (`0` locally until synced). |
| `created_by` | `UUID NULL` | `TEXT NULL` | Acting employee who performed creation (not uploading session). |
| `updated_by` | `UUID NULL` | `TEXT NULL` | Acting employee who performed last edit. |
| `device_id` | `UUID NULL` | `TEXT NULL` | Originating device UUID. |

*(Date-only fields use `DATE` / `'YYYY-MM-DD'` separate from optional `TIME` / `'HH:MM'`.)*

---

## 4. Entity-Relationship Overview

```mermaid
erDiagram
  ORGANIZATIONS ||--o{ BRANCHES : has
  ORGANIZATIONS ||--o{ DEVICES : registers
  ORGANIZATIONS ||--o{ ROLES : defines
  ROLES ||--o{ ROLE_PERMISSIONS : grants
  ORGANIZATIONS ||--o{ EMPLOYEES : employs
  BRANCHES ||--o{ EMPLOYEES : assigns
  ROLES ||--o{ EMPLOYEES : assigns
  EMPLOYEES ||--o{ EMPLOYEE_PERMISSION_OVERRIDES : reserved

  PRODUCT_CATEGORIES ||--o{ PRODUCTS : groups
  PRODUCTS ||--o{ PRODUCT_VARIANTS : has
  PRODUCT_VARIANTS ||--o{ PHYSICAL_UNITS : tracks
  BRANCHES ||--o{ PHYSICAL_UNITS : holds
  PHYSICAL_UNITS ||--o{ STOCK_MOVEMENTS : audits

  CUSTOMERS ||--o{ ORDERS : places
  ORDERS ||--o{ ORDER_LINES : contains
  PHYSICAL_UNITS ||--o{ ORDER_LINES : assigned_to
  ORDER_LINES ||--o{ ORDER_LINE_PIECE_CHECKS : inspects
  ORDER_LINES ||--o{ UNIT_CONFLICTS : involved_in

  ORDER_LINES ||--o{ TAILORING_JOBS : one_way
  ORDER_LINES ||--o{ LAUNDRY_JOBS : one_way
  PHYSICAL_UNITS ||--o{ TAILORING_JOBS : optional_link
  PHYSICAL_UNITS ||--o{ LAUNDRY_JOBS : optional_link
  CUSTOMERS ||--o{ TAILORING_JOBS : optional_link
  CUSTOMERS ||--o{ LAUNDRY_JOBS : optional_link

  ORDERS ||--o{ PAYMENTS : receives
  CASH_SESSIONS ||--o{ PAYMENTS : shift_link
  EMPLOYEES ||--o{ CASH_SESSIONS : owns
```

---

## 5. Table-by-Table Specification

### Group A — Foundation, Tenancy, Devices & Access
- **`organizations`**: `id`, `name`, `logo_path`, `palette_json`, `default_locale` (`'ar'`), `currency_code` (`'EGP'`), `settings_json`, + sync cols.
- **`branches`**: `id`, `org_id`, `branch_num INT` (`UNIQUE (org_id, branch_num)`, formatted `01..99`), `name`, `phone`, `address`, `is_active`, + sync cols.
- **`devices`** *(server-assigned once online)*: `id`, `org_id`, `device_num INT` (`UNIQUE (org_id, device_num)`, **independent of branch**, formatted `000..999`), `name`, `platform` (`windows`/`android`), `is_revoked`, `registered_at`. Reinstalls / backup restores allocate a new row.
- **`roles`**: `id`, `org_id`, `name_ar`, `name_en`, `max_discount_percent INT NULL`, `is_system_default`, + sync cols.
- **`role_permissions`**: `(role_id, permission_key)` PK, `org_id`, + sync cols (soft-revoke via `archived_at`).
  - Keys: `can_discount`, `can_refund`, `can_cancel_order`, `can_resolve_conflicts`, `can_approve_cash_difference`, `can_edit_prices`, `can_manage_roles`, `can_manage_employees`, `can_view_all_branches`, `can_view_reports`.
- **`employees`**: `id` (client-generated GUID), `org_id` (single org only), `auth_user_id UUID UNIQUE NULL`, `branch_id`, `role_id`, `name`, `phone`, `is_active`, + sync cols.
- **`employee_permission_overrides`** *(reserved, no v1 UI)*: `(employee_id, permission_key)` PK, `org_id`, `allowed BOOL`, + sync cols.

### Group B — Catalog, Physical Units & Stock Audit
- **`product_categories`**: `id`, `org_id`, `name_ar`, `name_en`, `code_prefix` (`UNIQUE (org_id, code_prefix)`), `piece_checklist_json`, `field_definitions_json` (default `[]`, reserved), + sync cols.
- **`products`**: `id`, `org_id`, `category_id`, `name`, `name_search` (normalized Arabic: `أ إ آ→ا`, `ة→ه`, `ى→ي`, no tashkeel), `brand`, `description`, `is_rentable BOOL DEFAULT false`, `purchase_price BIGINT` (sent to all employees), `wholesale_price BIGINT NULL`, `sale_price BIGINT`, `rental_price BIGINT NULL`, `default_deposit BIGINT NULL`, `piece_checklist_override_json`, `custom_attributes_json` (default `{}`, reserved), + sync cols.
- **`product_variants`**: `id`, `org_id`, `product_id`, `color`, `size`, `sku NULL`, `low_stock_threshold INT NULL`, `custom_attributes_json` (default `{}`), + sync cols. *(No `factory_barcode` column.)*
- **`physical_units`**: `id`, `org_id`, `variant_id`, `branch_id`, `barcode` (indexed `(org_id, barcode)` — checked locally for uniqueness; duplicate on offline sync is kept and flagged rather than rejected; auto: `{CAT}-{VARIANT}-{BRANCH}{DEVICE}-{SEQ}` with unpadded `BRANCH` and `DEVICE` concatenated), `status` (`available` | `sold` | `retired` | `lost` | `damaged_out_of_service` — changed only by actions), `condition_note`, + sync cols.
- **`stock_movements`**: `id`, `org_id`, `branch_id`, `physical_unit_id`, `reason` (`purchase_receipt` | `sale` | `sale_cancel_restore` | `adjustment` | `retired` | `lost` | `damage_writeoff`), `order_line_id NULL`, `note`, + sync cols.

### Group C — Customers, Orders, Conflicts & Workshop Jobs
- **`customers`**: `id`, `org_id`, `name NOT NULL`, `name_search` (normalized Arabic), `primary_phone TEXT NOT NULL` (indexed, **not** `UNIQUE`), `secondary_phone TEXT NULL`, `notes`, `measurements_json`, `promo_consent BOOL`, + sync cols.
- **`orders`**: `id`, `org_id`, `branch_id`, `customer_id`, `order_type` (`sale` | `rental` | `service`, **immutable**), `invoice_number TEXT` (`UNIQUE (org_id, invoice_number)`, `{BB}{DDD}{SSSSSS}`), `paper_invoice_ref TEXT NULL`, `subtotal`, `discount_type` (`fixed` | `percent` | `NULL`), `discount_value`, `discount_amount`, `discount_reason`, `total_amount`, `status` (`active` | `completed` | `cancelled`), `cancelled_at`, `cancelled_by`, `cancel_reason`, `notes`, + sync cols.
- **`order_lines`**: `id`, `org_id`, `branch_id` (denormalized for fast branch pulls), `order_id`, `physical_unit_id NULL` (required for `sale`/`rental`, NULL allowed for `service` customer garment), `service_description NULL`, `unit_price`, `security_deposit`, `deposit_changed_by NULL`, `deposit_changed_at NULL`, `damage_fee BIGINT DEFAULT 0` (entered at return), `stage` (`booked` | `handed_over` | `returned` | `closed` | `cancelled`), `fitting_date` / `fitting_time` / `fitting_done_at` / `fitting_by`, `handover_date` / `handover_time` / `handover_done_at` / `handover_by`, `return_due_date` / `return_due_time` / `return_done_at` / `return_by`, `blocked_from DATE NULL`, `blocked_to DATE NULL`, `notes`, + sync cols. *(No duplicate tailor/wash date columns on `order_lines`; no DB overlap constraint.)*
- **`order_line_piece_checks`**: `id`, `org_id`, `branch_id`, `order_line_id`, `piece_key`, `piece_label`, `handover_state` (`pending` | `ok` | `missing` | `damaged`), `return_state` (`pending` | `ok` | `missing` | `damaged`), `note`, + sync cols.
- **`unit_conflicts`**: `id`, `org_id`, `branch_id` (unit's branch), `physical_unit_id`, `conflict_type` (`rental_overlap` | `double_sale` | `rent_vs_sale`), `order_line_a_id`, `order_line_b_id` (`CHECK (order_line_a_id < order_line_b_id)`, `UNIQUE (org_id, order_line_a_id, order_line_b_id)`), `status` (`open` | `resolved`), `resolved_by`, `resolved_at`, `resolution_note`, + sync cols. Closed automatically when overlap disappears or resolved by manager.
- **`tailoring_jobs`**: `id`, `org_id`, `branch_id`, `order_line_id NULL` (one-way link), `physical_unit_id NULL`, `customer_id NULL`, `item_description NULL`, `tailor_name NULL`, `measurements_json`, `alteration_notes`, `send_date` / `send_done_at`, `expected_return_date` / `return_done_at`, `cost BIGINT DEFAULT 0`, + sync cols. *(No `paid_amount` — customer charges live on `service` orders + `payments`.)*
- **`laundry_jobs`**: `id`, `org_id`, `branch_id`, `order_line_id NULL` (one-way link), `physical_unit_id NULL`, `customer_id NULL`, `item_description NULL`, `laundry_name NULL`, `phase` (`pre_pickup` | `post_return` | `standalone`), `send_date` / `send_done_at`, `expected_return_date` / `return_done_at`, `notes`, + sync cols.

### Group D — Cashbox, Payments & Attachments
- **`cash_sessions`**: `id`, `org_id`, `branch_id`, `employee_id` (one per employee per shift), `opened_at`, `closed_at`, `opening_cash`, `expected_cash`, `actual_cash`, `diff_amount`, `status` (`open` | `closed`), `diff_approved_by`, `diff_approved_at`, `diff_note`, + sync cols.
- **`payments`**: `id` (UUID, also idempotency key), `org_id`, `branch_id`, `order_id NOT NULL`, `order_line_id NULL` (**required** on `deposit_in`, `damage_deduction`, `deposit_refund`), `cash_session_id NULL` (populated on **all** payments; drawer reconciliation sums `method = 'cash'` only), `kind` (`payment` | `advance` | `deposit_in` | `damage_deduction` | `deposit_refund` | `refund`), `method` (`cash` | `vodafone_cash` | `instapay` | `bank` | `deposit_applied`), `amount BIGINT CHECK (amount > 0)`, `is_reversal BOOL DEFAULT false`, `reverses_payment_id NULL`, `reference NULL`, `note NULL`, `recorded_at`, + sync cols.
- **`attachments`** *(synced metadata only)*: `id`, `org_id`, `branch_id NULL` (`NULL` = shared product/customer photo; set for branch-scoped order/line/check/job photos), `owner_type`, `owner_id`, `purpose`, `storage_path NULL`, `mime_type`, `byte_size`, + sync cols.

### Group E — Server-Only & Device-Only Tables
- **Server-only (PostgreSQL):**
  - `org_sync_counters(org_id PK, last_seq BIGINT)` — `FOR UPDATE` on writes (one unique `sync_seq` per mutated row), `FOR SHARE` when reading `up_to` at start of pull.
  - `processed_operations(operation_id UUID PK, org_id, rpc_name, result_json, processed_at)` — idempotent retry ledger.
- **Device-only (Drift / SQLite, never synced):**
  - `local_outbox_ops(operation_id PK, seq_order, rpc_name, payload_json, writes_json, needs_json, status, last_error, employee_id, branch_id, created_at)`.
  - `local_sync_state(org_id PK, device_id, device_num, last_pulled_seq, last_synced_at, invoice_seq, barcode_seqs_json)`.
  - `local_attachment_files(attachment_id PK, local_path, upload_status, last_error, updated_at)`.
  - `local_auth_pins(employee_id, device_id, pin_hash, salt, updated_at, PK (employee_id, device_id))`.

---

## 6. Money, Handover & Blocked-Time Formulas

### Order & Deposit Math (ignore for `status = 'cancelled'`; reversals apply opposite sign)
```text
must_pay     = order.total_amount + SUM(order_lines.damage_fee)
paid         = SUM(advance + payment + damage_deduction - refund)
balance      = must_pay - paid
deposit_held = SUM(deposit_in - damage_deduction - deposit_refund)   [per line]
```
- **Handover allowed when:** `order.balance <= 0` (whole order paid before any suit leaves) **AND** `line.deposit_held >= line.security_deposit` (or employee sets `security_deposit = 0` with `deposit_changed_by`/`deposit_changed_at`).
- **Atomic handover:** Collecting remaining balance + deposit + marking line `'handed_over'` run in one RPC/transaction.

### Rental Conflict Blocking
- `blocked_from` = `MIN(tailor_send_date, pre_wash_send_date, handover_date)` (recalculated when line or jobs change).
- `blocked_to` = post-return wash return date (default: `return_due_date + 2 days`; uses actual return/wash dates once known).
- **Query-time overdue check:** if `stage = 'handed_over' AND return_done_at IS NULL AND today > return_due_date`, treat effective `blocked_to = GREATEST(blocked_to, today + 2 days)`.
- **Overlap check:** `A.blocked_from <= B.blocked_to AND B.blocked_from <= A.blocked_to` (excluding `'cancelled'` lines).

---

## 7. Key Indexes
- **Local (SQLite / Drift):**
  - `order_lines`: `(physical_unit_id, blocked_to)`, `(order_id)`, `(handover_date)`, `(return_due_date)`, `(fitting_date)`
  - `orders`: `(branch_id, created_at)`, `(customer_id)`
  - `customers`: `(primary_phone)`, `(secondary_phone)`, `(name_search)`
  - `products`: `(name_search)`, `(category_id)`
  - `physical_units`: `(variant_id, status)`, `(barcode)`
  - `payments`: `(order_id)`, `(cash_session_id)`
  - `tailoring_jobs` / `laundry_jobs`: `(order_line_id)`, `(send_date)`, `(expected_return_date)`
- **Server (PostgreSQL):**
  - Every synced table: `(org_id, sync_seq)`
  - Branch-scoped tables: `(org_id, branch_id, sync_seq)`
  - `UNIQUE (org_id, invoice_number)` on `orders`, `UNIQUE (org_id, barcode)` on `physical_units`
  - `UNIQUE (org_id, order_line_a_id, order_line_b_id)` on `unit_conflicts`
  - Composite FKs `(org_id, target_id)` across tenant tables

---

## 8. Sync Flow & Security Summary
1. **Local write:** One SQLite transaction writes business rows + `local_outbox_ops` (`writes_json`, `needs_json`) + `local_attachment_files` (if photos).
2. **Push outbox:** Send eligible ops (skipping any op whose `needs` or `writes` intersect a failed/held op's `writes`, propagating transitively). Network failure pauses and retries later. Server RPC checks `processed_operations`, checks permissions/org, assigns **unique `sync_seq` per mutated row** via `org_sync_counters FOR UPDATE`, detects collisions into `unit_conflicts`, handles `edited_at` LWW (bumping `sync_seq` on rejected older edits).
3. **Pull delta:** Server reads `up_to` from `org_sync_counters FOR SHARE`. Client pages `> last_pulled_seq AND <= up_to` (scoped to caller: owner = all branches, non-owner = shared + current branch), upserts into Drift, and saves `last_pulled_seq = up_to` **at the end**. Reset `last_pulled_seq` to `0` if scope widens.
4. **Files queue:** Upload `local_attachment_files` (`pending`/`failed`) separately to `{org_id}/{owner_type}/{id}.{ext}` in Supabase Storage.
5. **Security:** RLS enabled on all remote tables; no direct client writes (RPC-only). Storage checks `split_part(name, '/', 1)::uuid = current_org_id()`.

---

## 9. Remaining Small Open Items
- Offline actions by a disabled employee or revoked role (deferred to Slice 3/4).
- Offline-created employee signing in on a second device (deferred to Slice 3/4; requires syncing + online Supabase Auth provisioning).
- Confirm whether `physical_units.barcode` should stay a non-unique index with conflict flagging (handles offline manual entry & unpadded concatenation) or switch to padded/separated auto-barcodes.

### Confirmed in Slice 1 kickoff
- **Same-day rental turnaround disabled:** Inclusive overlap check (`A.blocked_from <= B.blocked_to AND B.blocked_from <= A.blocked_to`).
- **Customer refunds:** Separate `refund` kind keeping `amount > 0` for simpler calculations.
- **Data-entry mistake reversals:** Keep `amount > 0` with `is_reversal = true` and `reverses_payment_id` pointing to the mistaken row (same `kind`, negated in formulas so customer `'refund'` reports stay clean).
- **Synced handover warning:** Derive dynamically (`stage IN ('handed_over', 'returned', 'closed') AND (order.balance > 0 OR line.deposit_held < line.security_deposit)`); no stored column on `order_lines`.
- **Implementation order:** Start with local Drift database + pure Dart core rules (Slice 1) before Supabase SQL migrations. Dependencies approved (`drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `uuid`, `drift_dev`, `build_runner`).
