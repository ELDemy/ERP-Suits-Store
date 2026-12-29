# Database Tables Reference (v2 Draft — Complete Column-by-Column Guide)

> **Status:** Complete documentation of all **28 tables** from [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) (22 synced + 2 server-only + 4 device-only).
> Confirmed owner decisions are distinguished from the few items still pending confirmation. No migrations or Drift code have been generated yet.

---

## Quick Index

| Group | Table | Scope | Purpose |
| --- | --- | --- | --- |
| **A. Tenancy & Access** | [`organizations`](#1-organizations) | Synced (shared) | Tenant root, branding, locale, currency |
| | [`branches`](#2-branches) | Synced (shared) | Store branches and 2-digit invoice prefix (`branch_num`) |
| | [`devices`](#3-devices) | Server-assigned | Registered Windows/Android devices and org-wide `device_num` |
| | [`roles`](#4-roles) | Synced (shared) | Editable role definitions and discount caps |
| | [`role_permissions`](#5-role_permissions) | Synced (shared) | Permission flags granted to each role |
| | [`employees`](#6-employees) | Synced (shared) | Single-org staff records, branch and role assignment |
| | [`employee_permission_overrides`](#7-employee_permission_overrides-reserved) | Synced (reserved) | Future per-employee overrides (no v1 UI) |
| **B. Catalog & Stock** | [`product_categories`](#8-product_categories) | Synced (shared) | Categories, barcode prefix, default suit piece checklist |
| | [`products`](#9-products) | Synced (shared) | Sellable/rentable catalog items and prices |
| | [`product_variants`](#10-product_variants) | Synced (shared) | Color + size SKUs shown as catalog cards |
| | [`physical_units`](#11-physical_units) | Synced (branch/shared) | Individually barcoded items (suits & accessories) |
| | [`stock_movements`](#12-stock_movements) | Synced (branch) | Append-only audit log of physical stock changes |
| **C. Orders & Ops** | [`customers`](#13-customers) | Synced (shared) | Customer directory, phone lookup, measurements, consent |
| | [`orders`](#14-orders) | Synced (branch) | Sale, rental, and service headers + invoice numbering |
| | [`order_lines`](#15-order_lines) | Synced (branch) | Per-item stages, dates, deposit, damage fee, blocking window |
| | [`order_line_piece_checks`](#16-order_line_piece_checks) | Synced (branch) | Suit sub-piece inspection at handover and return |
| | [`unit_conflicts`](#17-unit_conflicts) | Synced (branch) | Flagged offline double-bookings, double-sales, rent-vs-sale |
| | [`tailoring_jobs`](#18-tailoring_jobs) | Synced (branch) | Order-linked, store maintenance, or walk-in tailoring |
| | [`laundry_jobs`](#19-laundry_jobs) | Synced (branch) | Pre-pickup, post-return, or standalone laundry jobs |
| **D. Finance & Files** | [`cash_sessions`](#20-cash_sessions) | Synced (branch) | One shift cashbox session per employee |
| | [`payments`](#21-payments) | Synced (branch) | Immutable money ledger (price, deposit, refund, deduction) |
| | [`attachments`](#22-attachments) | Synced (shared/branch) | Metadata for photos/files stored in Supabase Storage |
| **E. Server & Device** | [`org_sync_counters`](#23-org_sync_counters-server-only) | Server-only (PG) | Commit-ordered monotonic `sync_seq` counter per org |
| | [`processed_operations`](#24-processed_operations-server-only) | Server-only (PG) | RPC idempotency ledger for safe retries |
| | [`local_outbox_ops`](#25-local_outbox_ops-device-only) | Device-only (Drift) | Pending offline mutations with dependency sets |
| | [`local_sync_state`](#26-local_sync_state-device-only) | Device-only (Drift) | Pull cursor, device ID/number, local sequence counters |
| | [`local_attachment_files`](#27-local_attachment_files-device-only) | Device-only (Drift) | Local file paths and retryable upload queue |
| | [`local_auth_pins`](#28-local_auth_pins-device-only) | Device-only (Drift) | Salted slow PIN hash bound to `(employee_id, device_id)` |

---

## Shared Synced Columns (Convention for Groups A–D)

Every synced table includes these common columns (with `organizations` using `id` as its own org key instead of a redundant `org_id`, and `devices` handled as server-assigned):

| Column | PostgreSQL | SQLite (Drift) | Why it is here |
| --- | --- | --- | --- |
| `id` | `UUID PK` | `TEXT PK` | Client-generated UUID so offline devices can create rows and link foreign keys without waiting for the server. *(Composite PK tables like `role_permissions` use their natural pair.)* |
| `org_id` | `UUID NOT NULL` | `TEXT NOT NULL` | Hard multi-tenant isolation key. In PostgreSQL, foreign keys use composite `(org_id, target_id)` so a row can never reference another organization's record. |
| `created_at` | `TIMESTAMPTZ NOT NULL` | `TEXT NOT NULL` | Original creation time in ISO-8601 UTC on the originating device. |
| `edited_at` | `TIMESTAMPTZ NOT NULL` | `TEXT NOT NULL` | Raw client device timestamp of last edit. Drives last-write-wins (LWW) during offline sync without field-level merging. |
| `archived_at` | `TIMESTAMPTZ NULL` | `TEXT NULL` | Soft-archive marker replacing hard `DELETE`, so removals propagate via `sync_seq` and historical invoices/reports never break. |
| `sync_seq` | `BIGINT NOT NULL` | `INTEGER NOT NULL` | Unique sequence number per mutated row from `org_sync_counters` (`0` locally until synced). Guarantees pagination never skips rows. |
| `created_by` | `UUID NULL` | `TEXT NULL` | Acting employee who performed creation (not the session/device that uploaded it). |
| `updated_by` | `UUID NULL` | `TEXT NULL` | Acting employee who performed the last edit. |
| `device_id` | `UUID NULL` | `TEXT NULL` | Originating device UUID for audit and troubleshooting. |

**Data conventions across all tables:**
- **Money:** Stored strictly as integer minor units (**piasters, `EGP × 100`** — `BIGINT` in PG, 64-bit `INTEGER` in SQLite). Avoids floating-point rounding bugs. No VAT/tax in v1.
- **Dates vs. Times:** Date-only values use `DATE` / `'YYYY-MM-DD'`, separate from optional `TIME` / `'HH:MM'`, matching legacy AppSheet data (which had date-only schedules).
- **Phone numbers & invoice/barcode strings:** Always `TEXT` so leading zeroes and Western digits `0123456789` are preserved.
- **Arabic search:** `name_search` stores normalized Arabic (`أ إ آ → ا`, `ة → ه`, `ى → ي`, tashkeel removed) for fast, forgiving local SQLite `LIKE` search.

---

## Group A — Foundation, Tenancy, Devices & Access

### 1. `organizations`
**Role:** Root tenant record. One row per suit-store business (Five Star is the first customer).  
**Sync scope:** Shared to members of that org only.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Tenant identifier (replaces needing a separate `org_id` column). |
| `name` | `TEXT` | `NOT NULL` | Business display name. |
| `logo_path` | `TEXT` | `NULL` | Storage path for configurable brand logo (multi-tenant white-labeling). |
| `palette_json` | `TEXT` / `JSONB` | `NULL` | Optional brand theme colors JSON feeding `BrandConfig`. |
| `default_locale` | `TEXT` | `NOT NULL DEFAULT 'ar'` | Arabic primary, English supported. |
| `currency_code` | `TEXT` | `NOT NULL DEFAULT 'EGP'` | Explicit currency code for future multi-currency orgs. |
| `settings_json` | `TEXT` / `JSONB` | `NOT NULL DEFAULT '{}'` | Org-level configurable defaults without constant schema migrations. |
| + sync cols *(except `org_id`)* | — | — | Standard audit & LWW sync metadata. |

---

### 2. `branches`
**Role:** Physical store locations within an organization.  
**Sync scope:** Shared (all staff need branch metadata; non-owners only pull *transactional* data for their active branch).

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe branch ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `organizations` | Tenant boundary. |
| `branch_num` | `INT` / `INTEGER` | `NOT NULL`, `UNIQUE (org_id, branch_num)` | Numeric prefix formatted `01..99` for invoices (`{BB}{DDD}{SSSSSS}`). Not used in auto-barcodes (`{CAT}-{VARIANT}{DD}{SSSSS}`). |
| `name` | `TEXT` | `NOT NULL` | Branch display name (shown on compact Home header, receipts, filters). |
| `phone` | `TEXT` | `NULL` | Branch contact phone printed on invoices (text preserves leading zeroes). |
| `address` | `TEXT` | `NULL` | Branch address printed on invoices. |
| `is_active` | `BOOL` / `INTEGER` | `NOT NULL DEFAULT true` | Disable closed branches without breaking historical invoices. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 3. `devices`
**Role:** Server-assigned registry of provisioned Windows/Android installations.  
**Sync scope:** Assigned once online; cached in `local_sync_state`. *(Admin/audit table on server.)*

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Unique per app installation. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `organizations` | Tenant boundary. |
| `device_num` | `INT` / `INTEGER` | `NOT NULL`, `UNIQUE (org_id, device_num)` | Org-wide sequential number (independent of branch), `00..99` per `register_device` (2-digit zero-padded in `{CAT}-{VARIANT}{DD}{SSSSS}` barcodes and 3-digit zero-padded `000..099` in `{BB}{DDD}{SSSSSS}` invoices). Guarantees zero barcode and invoice-number collisions even if the same tablet switches branches. Reinstall or backup restore allocates a **new** row. |
| `name` | `TEXT` | `NOT NULL` | Human label (e.g., `"Cashier PC 1"`, `"Android Tablet 2"`). |
| `platform` | `TEXT` | `NOT NULL CHECK ('windows' \| 'android')` | Identifies platform for support/audit. |
| `is_revoked` | `BOOL` / `INTEGER` | `NOT NULL DEFAULT false` | Lets owner block lost/stolen devices from syncing. |
| `registered_at` | `TIMESTAMPTZ` / `TEXT` | `NOT NULL` | Initial provisioning timestamp. |

---

### 4. `roles`
**Role:** Editable employee types (e.g., Owner, Branch Manager, Cashier). Permissions live on roles and can be edited **offline** in v1.  
**Sync scope:** Shared reference table.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe role ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `name_ar` | `TEXT` | `NOT NULL` | Arabic role label. |
| `name_en` | `TEXT` | `NOT NULL` | English role label. |
| `max_discount_percent` | `INT` / `INTEGER` | `NULL` | Optional cap when `can_discount` is granted (e.g., cashier capped at 10%). `NULL` = no cap. |
| `is_system_default` | `BOOL` / `INTEGER` | `NOT NULL DEFAULT false` | Protects built-in Owner/Manager roles from accidental archiving. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 5. `role_permissions`
**Role:** Join table mapping each role to explicit capability keys.  
**Sync scope:** Shared reference table.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `role_id` | `UUID` / `TEXT` | `PK (part 1)`, FK → `roles` | Owning role. |
| `permission_key` | `TEXT` | `PK (part 2)` | Normalized key (`can_discount`, `can_refund`, `can_cancel_order`, `can_resolve_conflicts`, `can_approve_cash_difference`, `can_edit_prices`, `can_manage_roles`, `can_manage_employees`, `can_view_all_branches`, `can_view_reports`, `can_view_customer_ids`). |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary + composite FK safety. |
| + sync cols | — | — | Uses `archived_at` to soft-revoke a permission so revocations sync properly via `sync_seq` and can be re-enabled cleanly. |

---

### 6. `employees`
**Role:** Staff members within **one organization only** (no multi-org employees).  
**Sync scope:** Shared reference table (so every device can display actor names on orders/payments).

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | **Client-generated GUID** whether created online or offline, so offline-created staff can immediately perform actions attributed to them. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Single-org membership boundary. |
| `auth_user_id` | `UUID` / `TEXT` | `UNIQUE NULL` | Link to Supabase Auth user. **Nullable** so offline-created employees and imported legacy staff can exist before online Auth provisioning. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Assigned home branch selected during creation. |
| `role_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `roles` | Assigned role automatically granting its permissions. |
| `name` | `TEXT` | `NOT NULL` | Employee full name. |
| `phone` | `TEXT` | `NULL` | Contact number (`TEXT` preserves leading zeroes). |
| `is_active` | `BOOL` / `INTEGER` | `NOT NULL DEFAULT true` | Disable departing staff without deleting historical attribution. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 7. `employee_permission_overrides` *(reserved)*
**Role:** Schema placeholder for future per-employee exceptions without v1 UI.  
**Sync scope:** Shared reference table.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `employee_id` | `UUID` / `TEXT` | `PK (part 1)`, FK → `employees` | Target employee. |
| `permission_key` | `TEXT` | `PK (part 2)` | Same keys as `role_permissions`. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `allowed` | `BOOL` / `INTEGER` | `NOT NULL` | `true` grants, `false` denies overriding the role. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

## Group B — Catalog, Physical Units & Stock Audit

### 8. `product_categories`
**Role:** Groups catalog items (e.g., suits, blazers, shirts, shoes, ties), owns barcode prefix and default suit piece checklist.  
**Sync scope:** Shared reference table.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `name_ar` | `TEXT` | `NOT NULL` | Arabic category name. |
| `name_en` | `TEXT` | `NOT NULL` | English category name. |
| `code_prefix` | `TEXT` | `NOT NULL`, `UNIQUE (org_id, code_prefix)` | `{CAT}` segment used in auto-generated barcodes (`{CAT}-{VARIANT}{DD}{SSSSS}`). |
| `piece_checklist_json` | `TEXT` / `JSONB` | `NOT NULL DEFAULT '[]'` | Default pieces checked at handover/return for items in this category (e.g., jacket, pants, vest). Avoids multiplying barcodes per piece. |
| `field_definitions_json` | `TEXT` / `JSONB` | `NOT NULL DEFAULT '[]'` | Reserved extensibility metadata (no dynamic field-builder UI in v1). |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 9. `products`
**Role:** Sellable-by-default catalog models (optional rental pricing when `is_rentable = true`). Never hard-deleted — archived via `archived_at`.  
**Sync scope:** Shared reference table.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `category_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `product_categories` | Category link and default checklist inheritance. |
| `name` | `TEXT` | `NOT NULL` | Product display title. |
| `name_search` | `TEXT` | `NOT NULL` (indexed) | Normalized Arabic text for forgiving search. |
| `brand` | `TEXT` | `NULL` | Optional brand/label name. |
| `description` | `TEXT` | `NULL` | Optional details/fabric notes. |
| `is_rentable` | `BOOL` / `INTEGER` | `NOT NULL DEFAULT false` | Every product is sellable; this flag also allows renting. |
| `purchase_price` | `BIGINT` / `INTEGER` | `NOT NULL DEFAULT 0` | Cost in piasters. Sent to all employees (owner confirmed no cost-hiding table). |
| `wholesale_price` | `BIGINT` / `INTEGER` | `NULL` | Optional wholesale price in piasters. |
| `sale_price` | `BIGINT` / `INTEGER` | `NOT NULL DEFAULT 0` | Default retail sale price in piasters. |
| `rental_price` | `BIGINT` / `INTEGER` | `NULL` | Default rental price in piasters (used when `is_rentable = true`). |
| `default_deposit` | `BIGINT` / `INTEGER` | `NULL` | Default security deposit in piasters prefilled on rental lines. |
| `piece_checklist_override_json` | `TEXT` / `JSONB` | `NULL` | Overrides category's checklist for unusual products (e.g., 2-piece vs 3-piece suit). |
| `custom_attributes_json` | `TEXT` / `JSONB` | `NOT NULL DEFAULT '{}'` | Reserved extensibility attributes (no builder UI in v1). |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 10. `product_variants`
**Role:** Specific `(product, color, size)` SKU. The catalog UI renders **one card per variant** showing available physical unit count.  
**Sync scope:** Shared reference table. *(Intentionally no `factory_barcode` column — barcodes live strictly per physical unit.)*

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `product_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `products` | Parent product model. |
| `color` | `TEXT` | `NOT NULL` | Color label/filter value. |
| `size` | `TEXT` | `NOT NULL` | Size label/filter value. |
| `sku` | `TEXT` | `NULL` | Optional merchant code / `{VARIANT}` segment in auto-barcodes. |
| `low_stock_threshold` | `INT` / `INTEGER` | `NULL` | Optional reorder alert threshold. |
| `custom_attributes_json` | `TEXT` / `JSONB` | `NOT NULL DEFAULT '{}'` | Reserved extensibility attributes. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 11. `physical_units`
**Role:** Every **individual physical item** (suits AND accessories) tracked by its own unique barcode.  
**Sync scope:** Branch-scoped (owner pulls all branches).

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe unit ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `variant_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `product_variants` | Links unit to its catalog card. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Owning branch (interbranch transfers excluded). |
| `barcode` | `TEXT` | `NOT NULL`, **PG:** hard `UNIQUE (org_id, barcode)` · **SQLite:** indexed `(org_id, barcode)` | Scan, manual entry, or auto `{CAT}-{VARIANT}{DD}{SSSSS}` (2-digit zero-padded org-wide `device_num` `00..99` + 5-digit zero-padded `seq` `00001..99999`, e.g. `SUIT-NV520200001`). Checked locally on entry; hard `UNIQUE (org_id, barcode)` enforced on PostgreSQL. |
| `status` | `TEXT` | `NOT NULL CHECK` | `available` \| `sold` \| `retired` \| `lost` \| `damaged_out_of_service`. Changed **only** via explicit actions (never generic edit). `damaged_out_of_service` blocks all future bookings until repaired. |
| `condition_note` | `TEXT` | `NULL` | Optional note describing wear/damage/repairs. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

> **Confirmed (Slice 3):** PostgreSQL enforces hard `UNIQUE (org_id, barcode)` matching `DATABASE_SCHEMA.md` §2 rule #11 and §7, using `{CAT}-{VARIANT}{DD}{SSSSS}` so auto-generated codes across devices `00..99` cannot collide. Local SQLite keeps a non-unique `(org_id, barcode)` index alongside application-level duplicate checks.

---

### 12. `stock_movements`
**Role:** Append-only audit trail explaining *why* a physical unit entered or left sellable inventory.  
**Sync scope:** Branch-scoped.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe audit ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Branch where movement occurred. |
| `physical_unit_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `physical_units` | Exact unit affected. |
| `reason` | `TEXT` | `NOT NULL CHECK` | `purchase_receipt` \| `sale` \| `sale_cancel_restore` \| `adjustment` \| `retired` \| `lost` \| `damage_writeoff`. |
| `order_line_id` | `UUID` / `TEXT` | `NULL`, FK → `order_lines` | Links sales/cancellations back to the order line. |
| `note` | `TEXT` | `NULL` | Human explanation for adjustments/write-offs. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

## Group C — Customers, Orders, Conflicts & Workshop Jobs

### 13. `customers`
**Role:** Shared org-wide customer directory.  
**Sync scope:** **Shared across all branches** so a customer who rented at Branch 1 is found immediately at Branch 2.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe customer ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `name` | `TEXT` | `NOT NULL` | Customer name (required). |
| `name_search` | `TEXT` | `NOT NULL` (indexed) | Normalized Arabic search key. |
| `primary_phone` | `TEXT` | `NOT NULL` (indexed, **not** `UNIQUE`) | Preserves leading zeroes. Non-unique because families/legacy rows may share a phone; UI warns on match. |
| `secondary_phone` | `TEXT` | `NULL` (indexed) | Optional alternate number. |
| `notes` | `TEXT` | `NULL` | General customer notes. |
| `measurements_json` | `TEXT` / `JSONB` | `NULL` | Saved body measurements for quick reuse in fittings/tailoring. |
| `promo_consent` | `BOOL` / `INTEGER` | `NOT NULL DEFAULT false` | Tracks promotional messaging permission (required by business rules). |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 14. `orders`
**Role:** Immutable-type header for a customer transaction: `'sale'`, `'rental'`, or `'service'` (walk-in tailoring/laundry). **No mixed lines; rentals cannot convert to sales.**  
**Sync scope:** Branch-scoped.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Real primary key (UUID, offline safe). |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Branch owning the invoice/revenue. |
| `customer_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `customers` | Customer who placed the order. |
| `order_type` | `TEXT` | `NOT NULL CHECK` | `'sale'` \| `'rental'` \| `'service'` (**immutable** after creation). |
| `invoice_number` | `TEXT` | `NOT NULL`, `UNIQUE (org_id, invoice_number)` | Compact offline-generated `{BB}{DDD}{SSSSSS}` (2-digit branch + 3-digit org-wide device + 6-digit per-device sequence). `TEXT` keeps leading zeroes. |
| `paper_invoice_ref` | `TEXT` | `NULL` | Legacy AppSheet / physical paper receipt number kept separate from digital numbering. |
| `subtotal` | `BIGINT` / `INTEGER` | `NOT NULL` | Sum of line prices before discount (piasters). |
| `discount_type` | `TEXT` | `NULL CHECK ('fixed' \| 'percent')` | Order-level discount mode (`NULL` = no discount). |
| `discount_value` | `BIGINT` / `INTEGER` | `NULL` | Input value (piasters for `'fixed'`, integer percent for `'percent'`). |
| `discount_amount` | `BIGINT` / `INTEGER` | `NOT NULL DEFAULT 0` | Exact computed piasters deducted (frozen at write time so rounding/history never shifts). |
| `discount_reason` | `TEXT` | `NULL` | Optional reason/audit note. |
| `total_amount` | `BIGINT` / `INTEGER` | `NOT NULL` | `subtotal - discount_amount` (piasters; excludes damage fees which sit on lines). |
| `status` | `TEXT` | `NOT NULL CHECK` | `'active'` \| `'completed'` \| `'cancelled'`. Completes when all lines are `'closed'` or `'cancelled'`. |
| `cancelled_at` | `TIMESTAMPTZ` / `TEXT` | `NULL` | Timestamp of soft cancellation (allowed before handover with permission). |
| `cancelled_by` | `UUID` / `TEXT` | `NULL`, FK → `employees` | Employee who cancelled. |
| `cancel_reason` | `TEXT` | `NULL` | Required reason when `status = 'cancelled'`. |
| `notes` | `TEXT` | `NULL` | Order-level remarks. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 15. `order_lines`
**Role:** Individual item inside an order. Owns its own stage, dates, security deposit, damage fee, and availability blocking interval. **Tailoring/wash dates are NOT duplicated here** (they live on `tailoring_jobs` / `laundry_jobs`).  
**Sync scope:** Branch-scoped (`branch_id` denormalized for fast branch delta pulls).

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe line ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Denormalized from `orders` for direct `(org_id, branch_id, sync_seq)` pull filtering. |
| `order_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `orders` | Parent order. |
| `physical_unit_id` | `UUID` / `TEXT` | `NULL`, FK → `physical_units` | **Required** for `'sale'` and `'rental'` (exact unit assigned at entry); `NULL` allowed only for `'service'` (customer's own garment). |
| `service_description` | `TEXT` | `NULL` | Describes customer's own garment/service when `physical_unit_id IS NULL`. |
| `unit_price` | `BIGINT` / `INTEGER` | `NOT NULL` | Frozen historical line price in piasters (immune to later catalog price edits). |
| `security_deposit` | `BIGINT` / `INTEGER` | `NOT NULL DEFAULT 0` | Required deposit in piasters. Can be edited to `0` to waive handover deposit (audited below). |
| `deposit_changed_by` | `UUID` / `TEXT` | `NULL`, FK → `employees` | Who modified/waived `security_deposit`. |
| `deposit_changed_at` | `TIMESTAMPTZ` / `TEXT` | `NULL` | When `security_deposit` was modified/waived. |
| `damage_fee` | `BIGINT` / `INTEGER` | `NOT NULL DEFAULT 0` | Entered at return (piasters). Can be less than, equal to, or greater than `security_deposit`. |
| `stage` | `TEXT` | `NOT NULL CHECK` | `'booked'` \| `'handed_over'` \| `'returned'` \| `'closed'` \| `'cancelled'`. Kept minimal; prep work lives in linked jobs. |
| `fitting_date` / `fitting_time` | `DATE` / `TIME` | `NULL` | Scheduled fitting visit (nullable for purchases/legacy imports). |
| `fitting_done_at` / `fitting_by` | `TIMESTAMPTZ` / `UUID` | `NULL` | Actual completion timestamp and acting employee. |
| `handover_date` / `handover_time` | `DATE` / `TIME` | `NULL` | Scheduled handover/pickup. |
| `handover_done_at` / `handover_by` | `TIMESTAMPTZ` / `UUID` | `NULL` | Actual handover timestamp and acting employee. |
| `return_due_date` / `return_due_time` | `DATE` / `TIME` | `NULL` | Scheduled rental return (unused on sales; nullable for legacy rows). |
| `return_done_at` / `return_by` | `TIMESTAMPTZ` / `UUID` | `NULL` | Actual return timestamp and acting employee. |
| `blocked_from` | `DATE` / `TEXT` | `NULL` | Earliest of `tailor_send_date`, `pre_wash_send_date`, and `handover_date`. Recalculated on line/job edits. |
| `blocked_to` | `DATE` / `TEXT` | `NULL` | Post-return wash return date (default `return_due_date + 2 days`; updated from actual return/wash dates). **Inclusive `<=` overlap check — same-day turnaround disabled (confirmed).** Overdue rule extends effective `blocked_to` to `GREATEST(blocked_to, today + 2 days)` at query time. |
| `notes` | `TEXT` | `NULL` | Line-level notes. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

*(Confirmed: synced handover warning is derived dynamically — no extra column on `order_lines`: `stage IN ('handed_over', 'returned', 'closed') AND (order.balance > 0 OR line.deposit_held < line.security_deposit)`.)*

---

### 16. `order_line_piece_checks`
**Role:** Tracks each sub-piece of a suit (e.g., jacket, pants, vest) at handover and return so missing/damaged sub-pieces are caught without creating extra barcodes.  
**Sync scope:** Branch-scoped.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe check ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Direct branch delta pulls. |
| `order_line_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `order_lines` | Parent line being inspected. |
| `piece_key` | `TEXT` | `NOT NULL` | Stable machine key (e.g., `'jacket'`, `'pants'`, `'vest'`). |
| `piece_label` | `TEXT` | `NOT NULL` | Snapshot display label frozen at order creation. |
| `handover_state` | `TEXT` | `NOT NULL CHECK` | `'pending'` \| `'ok'` \| `'missing'` \| `'damaged'`. |
| `return_state` | `TEXT` | `NOT NULL CHECK` | `'pending'` \| `'ok'` \| `'missing'` \| `'damaged'`. |
| `note` | `TEXT` | `NULL` | Optional inspection note (e.g., `"button missing on sleeve"`). |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 17. `unit_conflicts`
**Role:** Preserves **both** orders when offline devices collide on the same physical unit (never silently drops/rejects real transactions) and flags them for manager review.  
**Sync scope:** Branch-scoped (unit's branch).

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe conflict ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Unit's owning branch. |
| `physical_unit_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `physical_units` | Contested unit. |
| `conflict_type` | `TEXT` | `NOT NULL CHECK` | `'rental_overlap'` \| `'double_sale'` \| `'rent_vs_sale'`. |
| `order_line_a_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `order_lines` | Lower UUID of the pair (`CHECK (order_line_a_id < order_line_b_id)` prevents duplicate swapped pairs). |
| `order_line_b_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `order_lines` | Higher UUID of the pair. `UNIQUE (org_id, order_line_a_id, order_line_b_id)`. |
| `status` | `TEXT` | `NOT NULL CHECK` | `'open'` \| `'resolved'`. Auto-closes when overlap disappears or resolved via `can_resolve_conflicts`. |
| `resolved_by` | `UUID` / `TEXT` | `NULL`, FK → `employees` | Manager who resolved conflict. |
| `resolved_at` | `TIMESTAMPTZ` / `TEXT` | `NULL` | Resolution timestamp. |
| `resolution_note` | `TEXT` | `NULL` | How the conflict was fixed (reassigned unit, cancelled, etc.). |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

*(Confirmed in Slice 3: auto-barcodes use fixed-width `{CAT}-{VARIANT}{DD}{SSSSS}` with hard `UNIQUE (org_id, barcode)` on PostgreSQL, so no `barcode_conflicts` table is needed.)*

---

### 18. `tailoring_jobs`
**Role:** Tracks tailor send/receive work with **no supplier accounts**. Supports order-linked alterations, standalone store-owned unit maintenance, and walk-in customer garments (billed through `'service'` orders + `payments`).  
**Sync scope:** Branch-scoped.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe job ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Branch managing the job. |
| `order_line_id` | `UUID` / `TEXT` | `NULL`, FK → `order_lines` | Optional one-way link back to order line (avoids duplicate tailor dates on `order_lines`). |
| `physical_unit_id` | `UUID` / `TEXT` | `NULL`, FK → `physical_units` | Set for store-owned suits/accessories. |
| `customer_id` | `UUID` / `TEXT` | `NULL`, FK → `customers` | Set for walk-in customer garments. |
| `item_description` | `TEXT` | `NULL` | Free text for customer's own garment when not in catalog. |
| `tailor_name` | `TEXT` | `NULL` | Plain text tailor name (no supplier ledger). |
| `measurements_json` | `TEXT` / `JSONB` | `NULL` | Job-specific alteration measurements. |
| `alteration_notes` | `TEXT` | `NULL` | Instructions (hemming, waist, sleeves, etc.). |
| `send_date` / `send_done_at` | `DATE` / `TIMESTAMPTZ` | `NULL` | Planned send vs actual drop-off. `send_date` feeds `order_lines.blocked_from`. |
| `expected_return_date` / `return_done_at` | `DATE` / `TIMESTAMPTZ` | `NULL` | Planned return vs actual pickup from tailor. |
| `cost` | `BIGINT` / `INTEGER` | `NOT NULL DEFAULT 0` | Internal tailoring expense in piasters. *(No `paid_amount` — customer charges live on `'service'` orders + `payments`.)* |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 19. `laundry_jobs`
**Role:** Tracks dry-clean/laundry send and receive events with **no supplier accounts**.  
**Sync scope:** Branch-scoped.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe job ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Branch managing the job. |
| `order_line_id` | `UUID` / `TEXT` | `NULL`, FK → `order_lines` | Optional one-way link back to order line (avoids duplicate wash dates on `order_lines`). |
| `physical_unit_id` | `UUID` / `TEXT` | `NULL`, FK → `physical_units` | Store-owned unit being cleaned. |
| `customer_id` | `UUID` / `TEXT` | `NULL`, FK → `customers` | Walk-in customer garment owner. |
| `item_description` | `TEXT` | `NULL` | Free text for customer's own garment. |
| `laundry_name` | `TEXT` | `NULL` | Plain text laundry name (no supplier ledger). |
| `phase` | `TEXT` | `NOT NULL CHECK` | `'pre_pickup'` \| `'post_return'` \| `'standalone'`. Drives `blocked_from` (`pre_pickup`) vs `blocked_to` (`post_return`). |
| `send_date` / `send_done_at` | `DATE` / `TIMESTAMPTZ` | `NULL` | Planned vs actual send date. |
| `expected_return_date` / `return_done_at` | `DATE` / `TIMESTAMPTZ` | `NULL` | Planned vs actual return from laundry. |
| `notes` | `TEXT` | `NULL` | Stain/care instructions. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

## Group D — Cashbox, Payments & Attachments

### 20. `cash_sessions`
**Role:** One shift cashbox per employee per shift. Closing works offline; differences are approved via `can_approve_cash_difference`.  
**Sync scope:** Branch-scoped.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe shift ID. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Branch drawer location. |
| `employee_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `employees` | Shift owner (one session per employee per shift). |
| `opened_at` | `TIMESTAMPTZ` / `TEXT` | `NOT NULL` | Shift open time. |
| `closed_at` | `TIMESTAMPTZ` / `TEXT` | `NULL` | Shift close time. |
| `opening_cash` | `BIGINT` / `INTEGER` | `NOT NULL DEFAULT 0` | Starting cash float (piasters). |
| `expected_cash` | `BIGINT` / `INTEGER` | `NULL` | Computed at close from cash-only `payments` in this session (piasters). |
| `actual_cash` | `BIGINT` / `INTEGER` | `NULL` | Physically counted cash at close (piasters). |
| `diff_amount` | `BIGINT` / `INTEGER` | `NULL` | `actual_cash - expected_cash` (shortage negative, overage positive). |
| `status` | `TEXT` | `NOT NULL CHECK` | `'open'` \| `'closed'`. |
| `diff_approved_by` | `UUID` / `TEXT` | `NULL`, FK → `employees` | Manager approving any discrepancy. |
| `diff_approved_at` | `TIMESTAMPTZ` / `TEXT` | `NULL` | Approval timestamp. |
| `diff_note` | `TEXT` | `NULL` | Explanation of shortage/overage. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

---

### 21. `payments`
**Role:** Immutable money ledger separating price payments, advances, refundable security deposits, damage deductions, deposit refunds, and customer refunds. **Never hard-deleted.**  
**Sync scope:** Branch-scoped.

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Doubles as idempotency key so retries never double-charge. |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary. |
| `branch_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `branches` | Branch receiving/paying money. |
| `order_id` | `UUID` / `TEXT` | `NOT NULL`, FK → `orders` | Every payment links to an order (no unallocated wallet/credit in v1). |
| `order_line_id` | `UUID` / `TEXT` | `NULL`, FK → `order_lines` | **Required** when `kind` is `deposit_in`, `damage_deduction`, or `deposit_refund` (tracks deposit held per suit line). |
| `cash_session_id` | `UUID` / `TEXT` | `NULL`, FK → `cash_sessions` | Set on **all** payments for shift traceability; drawer cash math sums **`method = 'cash'` only**. |
| `kind` | `TEXT` | `NOT NULL CHECK` | `'payment'` \| `'advance'` \| `'deposit_in'` \| `'damage_deduction'` \| `'deposit_refund'` \| `'refund'`. Confirmed: customer refunds use `'refund'` with `amount > 0`. |
| `method` | `TEXT` | `NOT NULL CHECK` | `'cash'` \| `'vodafone_cash'` \| `'instapay'` \| `'bank'` \| `'deposit_applied'`. Enables split-method checkout. |
| `amount` | `BIGINT` / `INTEGER` | `NOT NULL CHECK (amount > 0)` | Always positive piasters; `kind` determines sign in balance/deposit formulas. |
| `is_reversal` | `BOOL` / `INTEGER` | `NOT NULL DEFAULT false` | *(Confirmed)* Marks an entry reversing a **data-entry mistake** on a prior row without deleting it or polluting customer `'refund'` reports. |
| `reverses_payment_id` | `UUID` / `TEXT` | `NULL`, FK → `payments` | *(Confirmed)* Points to the mistaken original row being reversed (keeps same `kind` and `amount > 0`; formulas negate it). |
| `reference` | `TEXT` | `NULL` | Optional transfer/InstaPay/Vodafone Cash reference number. |
| `note` | `TEXT` | `NULL` | Optional comment. |
| `recorded_at` | `TIMESTAMPTZ` / `TEXT` | `NOT NULL` | Business timestamp when money moved. |
| + sync cols | — | — | Standard audit & LWW sync metadata. |

**Formulas (excluding `status = 'cancelled'` as appropriate; reversals negate their `kind` if confirmed):**
```text
must_pay     = order.total_amount + SUM(order_lines.damage_fee)
paid         = SUM(advance + payment + damage_deduction - refund)
balance      = must_pay - paid
deposit_held = SUM(deposit_in - damage_deduction - deposit_refund)  [per line]
```

---

### 22. `attachments`
**Role:** Synced metadata for photos/documents (paper invoices, customer/employee IDs, product photos, damage photos). Actual binary files live in Supabase Storage and locally via `local_attachment_files`. See [ATTACHMENTS_AND_STORAGE.md](ATTACHMENTS_AND_STORAGE.md) for bucket security, cropping, compression, and plan sizing notes.  
**Sync scope:** `branch_id IS NULL` = shared (product/customer photos); `branch_id IS NOT NULL` = branch-scoped (order/line/piece-check/job photos).

| Column | PG / SQLite | Constraints | Why it exists |
| --- | --- | --- | --- |
| `id` | `UUID` / `TEXT` | `PK` | Offline-safe attachment ID (also filename stem in Storage). |
| `org_id` | `UUID` / `TEXT` | `NOT NULL` | Tenant boundary & Storage folder prefix (`{org_id}/{owner_type}/{id}.{ext}`). |
| `branch_id` | `UUID` / `TEXT` | `NULL`, FK → `branches` | Controls scoped delta pulls. |
| `owner_type` | `TEXT` | `NOT NULL` | Polymorphic parent (`'product'`, `'product_variant'`, `'customer'`, `'employee'`, `'order'`, `'order_line'`, `'piece_check'`, `'tailoring_job'`, `'laundry_job'`). No Drift `CHECK` constraint so new types fit cleanly. |
| `owner_id` | `UUID` / `TEXT` | `NOT NULL` | ID of the owning record. |
| `purpose` | `TEXT` | `NOT NULL` | Meaning (e.g., `'paper_invoice'`, `'national_id_front'`, `'national_id_back'`, `'product_photo'`, `'damage_before'`, `'damage_after'`). |
| `storage_path` | `TEXT` | `NULL` | Populated once uploaded to Supabase Storage. |
| `mime_type` | `TEXT` | `NOT NULL` | File MIME type (e.g., `'image/jpeg'`). |
| `byte_size` | `BIGINT` / `INTEGER` | `NOT NULL` | Compressed file size for transfer diagnostics. |
| + sync cols | — | — | Syncs metadata first before binary upload completes. |

---

## Group E — Server-Only (PostgreSQL) & Device-Only (Drift / SQLite)

### 23. `org_sync_counters` *(Server-only)*
**Role:** Single locked row per organization producing gap-free, commit-ordered `sync_seq` values (replaces Postgres `SEQUENCE` so concurrent commits never skip rows during pulls).

| Column | PG Type | Constraints | Why it exists |
| --- | --- | --- | --- |
| `org_id` | `UUID` | `PK`, FK → `organizations` | One counter row per org. |
| `last_seq` | `BIGINT` | `NOT NULL DEFAULT 0` | Locked `FOR UPDATE` on writes (unique `sync_seq` per mutated row), `FOR SHARE` when reading `up_to` at pull start. |

---

### 24. `processed_operations` *(Server-only)*
**Role:** Idempotency ledger ensuring retried offline RPCs never apply twice after a dropped network response.

| Column | PG Type | Constraints | Why it exists |
| --- | --- | --- | --- |
| `operation_id` | `UUID` | `PK` | Matches `local_outbox_ops.operation_id`. |
| `org_id` | `UUID` | `NOT NULL` | Tenant boundary. |
| `rpc_name` | `TEXT` | `NOT NULL` | Which server RPC ran. |
| `result_json` | `JSONB` | `NOT NULL` | Cached response returned verbatim on retry. |
| `processed_at` | `TIMESTAMPTZ` | `NOT NULL` | Timestamp of original execution. |

---

### 25. `local_outbox_ops` *(Device-only)*
**Role:** Durable offline queue persisted in the **same SQLite transaction** as business changes.

| Column | SQLite Type | Constraints | Why it exists |
| --- | --- | --- | --- |
| `operation_id` | `TEXT` | `PK` | UUID idempotency key sent to server RPC. |
| `seq_order` | `INTEGER` | `NOT NULL` | Local FIFO enqueue sequence. |
| `rpc_name` | `TEXT` | `NOT NULL` | Target PostgreSQL RPC function. |
| `payload_json` | `TEXT` | `NOT NULL` | Serialized command payload. |
| `writes_json` | `TEXT` | `NOT NULL` | JSON array of record IDs modified by this op. |
| `needs_json` | `TEXT` | `NOT NULL` | JSON array of record IDs this op depends on. Drives **dependency-scoped failure holding** (transitive) instead of stalling the whole queue. |
| `status` | `TEXT` | `NOT NULL` | `'pending'` \| `'syncing'` \| `'failed'` \| `'done'`. |
| `last_error` | `TEXT` | `NULL` | Structured/localized failure reason shown in sync UI. |
| `employee_id` | `TEXT` | `NOT NULL` | Acting employee who performed the offline work. |
| `branch_id` | `TEXT` | `NULL` | Branch context of the operation. |
| `created_at` | `TEXT` | `NOT NULL` | Local enqueue timestamp. |

---

### 26. `local_sync_state` *(Device-only)*
**Role:** Per-organization sync bookmark and local offline number counters on this device.

| Column | SQLite Type | Constraints | Why it exists |
| --- | --- | --- | --- |
| `org_id` | `TEXT` | `PK` | Isolates sync state per org. |
| `device_id` | `TEXT` | `NOT NULL` | Matches server `devices.id`. |
| `device_num` | `INTEGER` | `NOT NULL` | Org-wide sequential device number cached for offline invoices/barcodes. |
| `last_pulled_seq` | `INTEGER` | `NOT NULL DEFAULT 0` | Single pull cursor saved **at the end** of a pull. Reset to `0` if scope widens (e.g., promoted to all-branch access). |
| `last_synced_at` | `TEXT` | `NULL` | Displayed as sync freshness indicator. |
| `invoice_seq` | `INTEGER` | `NOT NULL DEFAULT 0` | Per-device monotonic counter for `{SSSSSS}` in invoice numbers. |
| `barcode_seqs_json` | `TEXT` | `NOT NULL DEFAULT '{}'` | Per-variant/prefix local counters for `{SEQ}` in auto-barcodes. |

---

### 27. `local_attachment_files` *(Device-only)*
**Role:** Tracks local image files and their separate retryable upload queue so DB metadata sync never waits on large images.

| Column | SQLite Type | Constraints | Why it exists |
| --- | --- | --- | --- |
| `attachment_id` | `TEXT` | `PK` | Matches `attachments.id`. |
| `local_path` | `TEXT` | `NOT NULL` | Path inside app-owned storage (kept until upload succeeds). |
| `upload_status` | `TEXT` | `NOT NULL` | `'pending'` \| `'uploading'` \| `'uploaded'` \| `'failed'`. |
| `last_error` | `TEXT` | `NULL` | Last transfer error for retry diagnostics. |
| `updated_at` | `TEXT` | `NOT NULL` | Last status update time. |

---

### 28. `local_auth_pins` *(Device-only)*
**Role:** Enables offline daily unlock independent of expired/revoked Supabase tokens. Never holds plaintext PINs or cloud password hashes.

| Column | SQLite Type | Constraints | Why it exists |
| --- | --- | --- | --- |
| `employee_id` | `TEXT` | `PK (part 1)` | Bound to one employee. |
| `device_id` | `TEXT` | `PK (part 2)` | Bound to this specific device. |
| `pin_hash` | `TEXT` | `NOT NULL` | Salted slow hash of the employee's local PIN. |
| `salt` | `TEXT` | `NOT NULL` | Per-record random cryptographic salt. |
| `updated_at` | `TEXT` | `NOT NULL` | Last PIN change timestamp. |
