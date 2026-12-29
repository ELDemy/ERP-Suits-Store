-- Five Star ERP — Slice 3 Migration 0001: Core PostgreSQL Schema
-- Mirrors local Drift tables (docs/architecture/DATABASE_SCHEMA.md v2) with:
--   * Composite tenant foreign keys (org_id, target_id)
--   * Hard UNIQUE (org_id, barcode) on physical_units (auto: {CAT}-{VARIANT}{DD}{SSSSS})
--   * Hard UNIQUE (org_id, invoice_number) on orders ({BB}{DDD}{SSSSSS})
--   * No DB overlap/exclusion constraints blocking offline bookings
--   * Server-only org_sync_counters and processed_operations

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =============================================================================
-- Server-only Sync Infrastructure
-- =============================================================================

CREATE TABLE IF NOT EXISTS org_sync_counters (
  org_id   UUID PRIMARY KEY,
  last_seq BIGINT NOT NULL DEFAULT 0 CHECK (last_seq >= 0)
);

CREATE TABLE IF NOT EXISTS processed_operations (
  operation_id UUID PRIMARY KEY,
  org_id       UUID NOT NULL,
  rpc_name     TEXT NOT NULL,
  result_json  JSONB NOT NULL DEFAULT '{}'::jsonb,
  processed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_processed_operations_org
  ON processed_operations (org_id, processed_at DESC);

-- =============================================================================
-- Group A — Foundation, Tenancy, Devices & Access
-- =============================================================================

CREATE TABLE IF NOT EXISTS organizations (
  id             UUID PRIMARY KEY,
  name           TEXT NOT NULL,
  logo_path      TEXT,
  palette_json   TEXT,
  default_locale TEXT NOT NULL DEFAULT 'ar',
  currency_code  TEXT NOT NULL DEFAULT 'EGP',
  settings_json  TEXT NOT NULL DEFAULT '{}',
  created_at     TIMESTAMPTZ NOT NULL,
  edited_at      TIMESTAMPTZ NOT NULL,
  archived_at    TIMESTAMPTZ,
  sync_seq       BIGINT NOT NULL DEFAULT 0,
  created_by     UUID,
  updated_by     UUID,
  device_id      UUID
);

CREATE INDEX IF NOT EXISTS idx_organizations_sync
  ON organizations (id, sync_seq);

CREATE TABLE IF NOT EXISTS branches (
  id          UUID PRIMARY KEY,
  org_id      UUID NOT NULL REFERENCES organizations (id),
  branch_num  INT NOT NULL CHECK (branch_num BETWEEN 1 AND 99),
  name        TEXT NOT NULL,
  phone       TEXT,
  address     TEXT,
  is_active   BOOLEAN NOT NULL DEFAULT true,
  created_at  TIMESTAMPTZ NOT NULL,
  edited_at   TIMESTAMPTZ NOT NULL,
  archived_at TIMESTAMPTZ,
  sync_seq    BIGINT NOT NULL DEFAULT 0,
  created_by  UUID,
  updated_by  UUID,
  device_id   UUID,
  UNIQUE (org_id, id),
  UNIQUE (org_id, branch_num)
);

CREATE INDEX IF NOT EXISTS idx_branches_org_sync
  ON branches (org_id, sync_seq);

CREATE TABLE IF NOT EXISTS devices (
  id            UUID PRIMARY KEY,
  org_id        UUID NOT NULL REFERENCES organizations (id),
  device_num    INT NOT NULL CHECK (device_num BETWEEN 0 AND 99),
  name          TEXT NOT NULL,
  platform      TEXT NOT NULL CHECK (platform IN ('windows', 'android')),
  is_revoked    BOOLEAN NOT NULL DEFAULT false,
  registered_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (org_id, device_num)
);

CREATE TABLE IF NOT EXISTS roles (
  id                   UUID PRIMARY KEY,
  org_id               UUID NOT NULL REFERENCES organizations (id),
  name_ar              TEXT NOT NULL,
  name_en              TEXT NOT NULL,
  max_discount_percent INT CHECK (max_discount_percent IS NULL OR max_discount_percent BETWEEN 0 AND 100),
  is_system_default    BOOLEAN NOT NULL DEFAULT false,
  created_at           TIMESTAMPTZ NOT NULL,
  edited_at            TIMESTAMPTZ NOT NULL,
  archived_at          TIMESTAMPTZ,
  sync_seq             BIGINT NOT NULL DEFAULT 0,
  created_by           UUID,
  updated_by           UUID,
  device_id            UUID,
  UNIQUE (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_roles_org_sync
  ON roles (org_id, sync_seq);

CREATE TABLE IF NOT EXISTS role_permissions (
  org_id         UUID NOT NULL REFERENCES organizations (id),
  role_id        UUID NOT NULL,
  permission_key TEXT NOT NULL,
  created_at     TIMESTAMPTZ NOT NULL,
  edited_at      TIMESTAMPTZ NOT NULL,
  archived_at    TIMESTAMPTZ,
  sync_seq       BIGINT NOT NULL DEFAULT 0,
  created_by     UUID,
  updated_by     UUID,
  device_id      UUID,
  PRIMARY KEY (role_id, permission_key),
  FOREIGN KEY (org_id, role_id) REFERENCES roles (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_role_permissions_org_sync
  ON role_permissions (org_id, sync_seq);

CREATE TABLE IF NOT EXISTS employees (
  id           UUID PRIMARY KEY,
  org_id       UUID NOT NULL REFERENCES organizations (id),
  auth_user_id UUID UNIQUE,
  branch_id    UUID NOT NULL,
  role_id      UUID NOT NULL,
  name         TEXT NOT NULL,
  phone        TEXT,
  is_active    BOOLEAN NOT NULL DEFAULT true,
  created_at   TIMESTAMPTZ NOT NULL,
  edited_at    TIMESTAMPTZ NOT NULL,
  archived_at  TIMESTAMPTZ,
  sync_seq     BIGINT NOT NULL DEFAULT 0,
  created_by   UUID,
  updated_by   UUID,
  device_id    UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, role_id) REFERENCES roles (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_employees_org_sync
  ON employees (org_id, sync_seq);

CREATE TABLE IF NOT EXISTS employee_permission_overrides (
  org_id         UUID NOT NULL REFERENCES organizations (id),
  employee_id    UUID NOT NULL,
  permission_key TEXT NOT NULL,
  allowed        BOOLEAN NOT NULL,
  created_at     TIMESTAMPTZ NOT NULL,
  edited_at      TIMESTAMPTZ NOT NULL,
  archived_at    TIMESTAMPTZ,
  sync_seq       BIGINT NOT NULL DEFAULT 0,
  created_by     UUID,
  updated_by     UUID,
  device_id      UUID,
  PRIMARY KEY (employee_id, permission_key),
  FOREIGN KEY (org_id, employee_id) REFERENCES employees (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_emp_perm_overrides_org_sync
  ON employee_permission_overrides (org_id, sync_seq);

-- =============================================================================
-- Group B — Catalog, Physical Units & Stock Audit
-- =============================================================================

CREATE TABLE IF NOT EXISTS product_categories (
  id                     UUID PRIMARY KEY,
  org_id                 UUID NOT NULL REFERENCES organizations (id),
  name_ar                TEXT NOT NULL,
  name_en                TEXT NOT NULL,
  code_prefix            TEXT NOT NULL,
  piece_checklist_json   TEXT NOT NULL DEFAULT '[]',
  field_definitions_json TEXT NOT NULL DEFAULT '[]',
  created_at             TIMESTAMPTZ NOT NULL,
  edited_at              TIMESTAMPTZ NOT NULL,
  archived_at            TIMESTAMPTZ,
  sync_seq               BIGINT NOT NULL DEFAULT 0,
  created_by             UUID,
  updated_by             UUID,
  device_id              UUID,
  UNIQUE (org_id, id),
  UNIQUE (org_id, code_prefix)
);

CREATE INDEX IF NOT EXISTS idx_product_categories_org_sync
  ON product_categories (org_id, sync_seq);

CREATE TABLE IF NOT EXISTS products (
  id                            UUID PRIMARY KEY,
  org_id                        UUID NOT NULL REFERENCES organizations (id),
  category_id                   UUID NOT NULL,
  name                          TEXT NOT NULL,
  name_search                   TEXT NOT NULL,
  brand                         TEXT,
  description                   TEXT,
  is_rentable                   BOOLEAN NOT NULL DEFAULT false,
  purchase_price                BIGINT NOT NULL DEFAULT 0 CHECK (purchase_price >= 0),
  wholesale_price               BIGINT CHECK (wholesale_price IS NULL OR wholesale_price >= 0),
  sale_price                    BIGINT NOT NULL DEFAULT 0 CHECK (sale_price >= 0),
  rental_price                  BIGINT CHECK (rental_price IS NULL OR rental_price >= 0),
  default_deposit               BIGINT CHECK (default_deposit IS NULL OR default_deposit >= 0),
  piece_checklist_override_json TEXT,
  custom_attributes_json        TEXT NOT NULL DEFAULT '{}',
  created_at                    TIMESTAMPTZ NOT NULL,
  edited_at                     TIMESTAMPTZ NOT NULL,
  archived_at                   TIMESTAMPTZ,
  sync_seq                      BIGINT NOT NULL DEFAULT 0,
  created_by                    UUID,
  updated_by                    UUID,
  device_id                     UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, category_id) REFERENCES product_categories (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_products_org_sync
  ON products (org_id, sync_seq);
CREATE INDEX IF NOT EXISTS idx_products_name_search
  ON products (org_id, name_search);

CREATE TABLE IF NOT EXISTS product_variants (
  id                     UUID PRIMARY KEY,
  org_id                 UUID NOT NULL REFERENCES organizations (id),
  product_id             UUID NOT NULL,
  color                  TEXT NOT NULL,
  size                   TEXT NOT NULL,
  sku                    TEXT,
  low_stock_threshold    INT,
  custom_attributes_json TEXT NOT NULL DEFAULT '{}',
  created_at             TIMESTAMPTZ NOT NULL,
  edited_at              TIMESTAMPTZ NOT NULL,
  archived_at            TIMESTAMPTZ,
  sync_seq               BIGINT NOT NULL DEFAULT 0,
  created_by             UUID,
  updated_by             UUID,
  device_id              UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, product_id) REFERENCES products (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_product_variants_org_sync
  ON product_variants (org_id, sync_seq);

CREATE TABLE IF NOT EXISTS physical_units (
  id             UUID PRIMARY KEY,
  org_id         UUID NOT NULL REFERENCES organizations (id),
  variant_id     UUID NOT NULL,
  branch_id      UUID NOT NULL,
  barcode        TEXT NOT NULL,
  status         TEXT NOT NULL CHECK (status IN ('available', 'sold', 'retired', 'lost', 'damaged_out_of_service')),
  condition_note TEXT,
  created_at     TIMESTAMPTZ NOT NULL,
  edited_at      TIMESTAMPTZ NOT NULL,
  archived_at    TIMESTAMPTZ,
  sync_seq       BIGINT NOT NULL DEFAULT 0,
  created_by     UUID,
  updated_by     UUID,
  device_id      UUID,
  UNIQUE (org_id, id),
  UNIQUE (org_id, barcode),
  FOREIGN KEY (org_id, variant_id) REFERENCES product_variants (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_physical_units_org_branch_sync
  ON physical_units (org_id, branch_id, sync_seq);
CREATE INDEX IF NOT EXISTS idx_physical_units_variant_status
  ON physical_units (org_id, variant_id, status);

-- =============================================================================
-- Group C — Customers, Orders, Conflicts & Workshop Jobs
-- =============================================================================

CREATE TABLE IF NOT EXISTS customers (
  id                UUID PRIMARY KEY,
  org_id            UUID NOT NULL REFERENCES organizations (id),
  name              TEXT NOT NULL,
  name_search       TEXT NOT NULL,
  primary_phone     TEXT NOT NULL,
  secondary_phone   TEXT,
  notes             TEXT,
  measurements_json TEXT,
  promo_consent     BOOLEAN NOT NULL DEFAULT false,
  created_at        TIMESTAMPTZ NOT NULL,
  edited_at         TIMESTAMPTZ NOT NULL,
  archived_at       TIMESTAMPTZ,
  sync_seq          BIGINT NOT NULL DEFAULT 0,
  created_by        UUID,
  updated_by        UUID,
  device_id         UUID,
  UNIQUE (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_customers_org_sync
  ON customers (org_id, sync_seq);
CREATE INDEX IF NOT EXISTS idx_customers_phones
  ON customers (org_id, primary_phone, secondary_phone);

CREATE TABLE IF NOT EXISTS orders (
  id                UUID PRIMARY KEY,
  org_id            UUID NOT NULL REFERENCES organizations (id),
  branch_id         UUID NOT NULL,
  customer_id       UUID NOT NULL,
  order_type        TEXT NOT NULL CHECK (order_type IN ('sale', 'rental', 'service')),
  invoice_number    TEXT NOT NULL,
  paper_invoice_ref TEXT,
  subtotal          BIGINT NOT NULL CHECK (subtotal >= 0),
  discount_type     TEXT CHECK (discount_type IS NULL OR discount_type IN ('fixed', 'percent')),
  discount_value    BIGINT,
  discount_amount   BIGINT NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
  discount_reason   TEXT,
  total_amount      BIGINT NOT NULL CHECK (total_amount >= 0),
  status            TEXT NOT NULL CHECK (status IN ('active', 'completed', 'cancelled')),
  cancelled_at      TIMESTAMPTZ,
  cancelled_by      UUID,
  cancel_reason     TEXT,
  notes             TEXT,
  created_at        TIMESTAMPTZ NOT NULL,
  edited_at         TIMESTAMPTZ NOT NULL,
  archived_at       TIMESTAMPTZ,
  sync_seq          BIGINT NOT NULL DEFAULT 0,
  created_by        UUID,
  updated_by        UUID,
  device_id         UUID,
  UNIQUE (org_id, id),
  UNIQUE (org_id, invoice_number),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, customer_id) REFERENCES customers (org_id, id),
  FOREIGN KEY (org_id, cancelled_by) REFERENCES employees (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_orders_org_branch_sync
  ON orders (org_id, branch_id, sync_seq);

CREATE TABLE IF NOT EXISTS order_lines (
  id                  UUID PRIMARY KEY,
  org_id              UUID NOT NULL REFERENCES organizations (id),
  branch_id           UUID NOT NULL,
  order_id            UUID NOT NULL,
  physical_unit_id    UUID,
  service_description TEXT,
  unit_price          BIGINT NOT NULL CHECK (unit_price >= 0),
  security_deposit    BIGINT NOT NULL DEFAULT 0 CHECK (security_deposit >= 0),
  deposit_changed_by  UUID,
  deposit_changed_at  TIMESTAMPTZ,
  damage_fee          BIGINT NOT NULL DEFAULT 0 CHECK (damage_fee >= 0),
  stage               TEXT NOT NULL CHECK (stage IN ('booked', 'handed_over', 'returned', 'closed', 'cancelled')),
  fitting_date        DATE,
  fitting_time        TIME,
  fitting_done_at     TIMESTAMPTZ,
  fitting_by          UUID,
  handover_date       DATE,
  handover_time       TIME,
  handover_done_at    TIMESTAMPTZ,
  handover_by         UUID,
  return_due_date     DATE,
  return_due_time     TIME,
  return_done_at      TIMESTAMPTZ,
  return_by           UUID,
  blocked_from        DATE,
  blocked_to          DATE,
  notes               TEXT,
  created_at          TIMESTAMPTZ NOT NULL,
  edited_at           TIMESTAMPTZ NOT NULL,
  archived_at         TIMESTAMPTZ,
  sync_seq            BIGINT NOT NULL DEFAULT 0,
  created_by          UUID,
  updated_by          UUID,
  device_id           UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, order_id) REFERENCES orders (org_id, id),
  FOREIGN KEY (org_id, physical_unit_id) REFERENCES physical_units (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_order_lines_org_branch_sync
  ON order_lines (org_id, branch_id, sync_seq);
CREATE INDEX IF NOT EXISTS idx_order_lines_unit_blocked
  ON order_lines (org_id, physical_unit_id, blocked_to);

CREATE TABLE IF NOT EXISTS stock_movements (
  id               UUID PRIMARY KEY,
  org_id           UUID NOT NULL REFERENCES organizations (id),
  branch_id        UUID NOT NULL,
  physical_unit_id UUID NOT NULL,
  reason           TEXT NOT NULL CHECK (reason IN ('purchase_receipt', 'sale', 'sale_cancel_restore', 'adjustment', 'retired', 'lost', 'damage_writeoff')),
  order_line_id    UUID,
  note             TEXT,
  created_at       TIMESTAMPTZ NOT NULL,
  edited_at        TIMESTAMPTZ NOT NULL,
  archived_at      TIMESTAMPTZ,
  sync_seq         BIGINT NOT NULL DEFAULT 0,
  created_by       UUID,
  updated_by       UUID,
  device_id        UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, physical_unit_id) REFERENCES physical_units (org_id, id),
  FOREIGN KEY (org_id, order_line_id) REFERENCES order_lines (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_stock_movements_org_branch_sync
  ON stock_movements (org_id, branch_id, sync_seq);

CREATE TABLE IF NOT EXISTS order_line_piece_checks (
  id             UUID PRIMARY KEY,
  org_id         UUID NOT NULL REFERENCES organizations (id),
  branch_id      UUID NOT NULL,
  order_line_id  UUID NOT NULL,
  piece_key      TEXT NOT NULL,
  piece_label    TEXT NOT NULL,
  handover_state TEXT NOT NULL DEFAULT 'pending' CHECK (handover_state IN ('pending', 'ok', 'missing', 'damaged')),
  return_state   TEXT NOT NULL DEFAULT 'pending' CHECK (return_state IN ('pending', 'ok', 'missing', 'damaged')),
  note           TEXT,
  created_at     TIMESTAMPTZ NOT NULL,
  edited_at      TIMESTAMPTZ NOT NULL,
  archived_at    TIMESTAMPTZ,
  sync_seq       BIGINT NOT NULL DEFAULT 0,
  created_by     UUID,
  updated_by     UUID,
  device_id      UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, order_line_id) REFERENCES order_lines (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_piece_checks_org_branch_sync
  ON order_line_piece_checks (org_id, branch_id, sync_seq);

CREATE TABLE IF NOT EXISTS unit_conflicts (
  id               UUID PRIMARY KEY,
  org_id           UUID NOT NULL REFERENCES organizations (id),
  branch_id        UUID NOT NULL,
  physical_unit_id UUID NOT NULL,
  conflict_type    TEXT NOT NULL CHECK (conflict_type IN ('rental_overlap', 'double_sale', 'rent_vs_sale')),
  order_line_a_id  UUID NOT NULL,
  order_line_b_id  UUID NOT NULL,
  status           TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'resolved')),
  resolved_by      UUID,
  resolved_at      TIMESTAMPTZ,
  resolution_note  TEXT,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  edited_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  archived_at      TIMESTAMPTZ,
  sync_seq         BIGINT NOT NULL DEFAULT 0,
  created_by       UUID,
  updated_by       UUID,
  device_id        UUID,
  CHECK (order_line_a_id < order_line_b_id),
  UNIQUE (org_id, id),
  UNIQUE (org_id, order_line_a_id, order_line_b_id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, physical_unit_id) REFERENCES physical_units (org_id, id),
  FOREIGN KEY (org_id, order_line_a_id) REFERENCES order_lines (org_id, id),
  FOREIGN KEY (org_id, order_line_b_id) REFERENCES order_lines (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_unit_conflicts_org_branch_sync
  ON unit_conflicts (org_id, branch_id, sync_seq);

CREATE TABLE IF NOT EXISTS tailoring_jobs (
  id                   UUID PRIMARY KEY,
  org_id               UUID NOT NULL REFERENCES organizations (id),
  branch_id            UUID NOT NULL,
  order_line_id        UUID,
  physical_unit_id     UUID,
  customer_id          UUID,
  item_description     TEXT,
  tailor_name          TEXT,
  measurements_json    TEXT,
  alteration_notes     TEXT,
  send_date            DATE,
  send_done_at         TIMESTAMPTZ,
  expected_return_date DATE,
  return_done_at       TIMESTAMPTZ,
  cost                 BIGINT NOT NULL DEFAULT 0 CHECK (cost >= 0),
  created_at           TIMESTAMPTZ NOT NULL,
  edited_at            TIMESTAMPTZ NOT NULL,
  archived_at          TIMESTAMPTZ,
  sync_seq             BIGINT NOT NULL DEFAULT 0,
  created_by           UUID,
  updated_by           UUID,
  device_id            UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, order_line_id) REFERENCES order_lines (org_id, id),
  FOREIGN KEY (org_id, physical_unit_id) REFERENCES physical_units (org_id, id),
  FOREIGN KEY (org_id, customer_id) REFERENCES customers (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_tailoring_jobs_org_branch_sync
  ON tailoring_jobs (org_id, branch_id, sync_seq);

CREATE TABLE IF NOT EXISTS laundry_jobs (
  id                   UUID PRIMARY KEY,
  org_id               UUID NOT NULL REFERENCES organizations (id),
  branch_id            UUID NOT NULL,
  order_line_id        UUID,
  physical_unit_id     UUID,
  customer_id          UUID,
  item_description     TEXT,
  laundry_name         TEXT,
  phase                TEXT NOT NULL CHECK (phase IN ('pre_pickup', 'post_return', 'standalone')),
  send_date            DATE,
  send_done_at         TIMESTAMPTZ,
  expected_return_date DATE,
  return_done_at       TIMESTAMPTZ,
  notes                TEXT,
  created_at           TIMESTAMPTZ NOT NULL,
  edited_at            TIMESTAMPTZ NOT NULL,
  archived_at          TIMESTAMPTZ,
  sync_seq             BIGINT NOT NULL DEFAULT 0,
  created_by           UUID,
  updated_by           UUID,
  device_id            UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, order_line_id) REFERENCES order_lines (org_id, id),
  FOREIGN KEY (org_id, physical_unit_id) REFERENCES physical_units (org_id, id),
  FOREIGN KEY (org_id, customer_id) REFERENCES customers (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_laundry_jobs_org_branch_sync
  ON laundry_jobs (org_id, branch_id, sync_seq);

-- =============================================================================
-- Group D — Cashbox, Payments & Attachments
-- =============================================================================

CREATE TABLE IF NOT EXISTS cash_sessions (
  id               UUID PRIMARY KEY,
  org_id           UUID NOT NULL REFERENCES organizations (id),
  branch_id        UUID NOT NULL,
  employee_id      UUID NOT NULL,
  opened_at        TIMESTAMPTZ NOT NULL,
  closed_at        TIMESTAMPTZ,
  opening_cash     BIGINT NOT NULL DEFAULT 0 CHECK (opening_cash >= 0),
  expected_cash    BIGINT,
  actual_cash      BIGINT,
  diff_amount      BIGINT,
  status           TEXT NOT NULL CHECK (status IN ('open', 'closed')),
  diff_approved_by UUID,
  diff_approved_at TIMESTAMPTZ,
  diff_note        TEXT,
  created_at       TIMESTAMPTZ NOT NULL,
  edited_at        TIMESTAMPTZ NOT NULL,
  archived_at      TIMESTAMPTZ,
  sync_seq         BIGINT NOT NULL DEFAULT 0,
  created_by       UUID,
  updated_by       UUID,
  device_id        UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, employee_id) REFERENCES employees (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_cash_sessions_org_branch_sync
  ON cash_sessions (org_id, branch_id, sync_seq);

CREATE TABLE IF NOT EXISTS payments (
  id                  UUID PRIMARY KEY,
  org_id              UUID NOT NULL REFERENCES organizations (id),
  branch_id           UUID NOT NULL,
  order_id            UUID NOT NULL,
  order_line_id       UUID,
  cash_session_id     UUID,
  kind                TEXT NOT NULL CHECK (kind IN ('payment', 'advance', 'deposit_in', 'damage_deduction', 'deposit_refund', 'refund')),
  method              TEXT NOT NULL CHECK (method IN ('cash', 'vodafone_cash', 'instapay', 'bank', 'deposit_applied')),
  amount              BIGINT NOT NULL CHECK (amount > 0),
  is_reversal         BOOLEAN NOT NULL DEFAULT false,
  reverses_payment_id UUID,
  reference           TEXT,
  note                TEXT,
  recorded_at         TIMESTAMPTZ NOT NULL,
  created_at          TIMESTAMPTZ NOT NULL,
  edited_at           TIMESTAMPTZ NOT NULL,
  archived_at         TIMESTAMPTZ,
  sync_seq            BIGINT NOT NULL DEFAULT 0,
  created_by          UUID,
  updated_by          UUID,
  device_id           UUID,
  CHECK (kind NOT IN ('deposit_in', 'damage_deduction', 'deposit_refund') OR order_line_id IS NOT NULL),
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id),
  FOREIGN KEY (org_id, order_id) REFERENCES orders (org_id, id),
  FOREIGN KEY (org_id, order_line_id) REFERENCES order_lines (org_id, id),
  FOREIGN KEY (org_id, cash_session_id) REFERENCES cash_sessions (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_payments_org_branch_sync
  ON payments (org_id, branch_id, sync_seq);

CREATE TABLE IF NOT EXISTS attachments (
  id           UUID PRIMARY KEY,
  org_id       UUID NOT NULL REFERENCES organizations (id),
  branch_id    UUID,
  owner_type   TEXT NOT NULL,
  owner_id     UUID NOT NULL,
  purpose      TEXT NOT NULL,
  storage_path TEXT,
  mime_type    TEXT NOT NULL,
  byte_size    BIGINT NOT NULL CHECK (byte_size >= 0),
  created_at   TIMESTAMPTZ NOT NULL,
  edited_at    TIMESTAMPTZ NOT NULL,
  archived_at  TIMESTAMPTZ,
  sync_seq     BIGINT NOT NULL DEFAULT 0,
  created_by   UUID,
  updated_by   UUID,
  device_id    UUID,
  UNIQUE (org_id, id),
  FOREIGN KEY (org_id, branch_id) REFERENCES branches (org_id, id)
);

CREATE INDEX IF NOT EXISTS idx_attachments_org_sync
  ON attachments (org_id, sync_seq);

