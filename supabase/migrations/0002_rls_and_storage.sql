-- Five Star ERP — Slice 3 Migration 0002: RLS & Storage Policies
-- Security model:
--   * RLS enabled on ALL synced & server-only tables.
--   * Direct client INSERT/UPDATE/DELETE disabled (RPC-only SECURITY DEFINER).
--   * Non-owner employees read shared org tables + their own branch only.
--   * Employees with 'can_view_all_branches' read all branches in their org.
--   * File binaries live in private Backblaze B2 buckets ('five-star-ids' and
--     'five-star-files'), accessed via short-lived presigned URLs from a
--     server-side Supabase Edge Function (never put B2 keys in Flutter).
--   * Attachment metadata RLS restricts employee IDs to 'can_manage_employees'
--     and customer IDs to 'can_view_customer_ids'.

-- =============================================================================
-- Caller Identity Helper Functions
-- =============================================================================

CREATE OR REPLACE FUNCTION current_employee_row()
RETURNS employees
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT e.*
  FROM employees e
  WHERE e.auth_user_id = auth.uid()
    AND e.is_active = true
    AND e.archived_at IS NULL
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION current_org_id()
RETURNS UUID
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT (current_employee_row()).org_id;
$$;

CREATE OR REPLACE FUNCTION current_employee_id()
RETURNS UUID
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT (current_employee_row()).id;
$$;

CREATE OR REPLACE FUNCTION current_branch_id()
RETURNS UUID
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT (current_employee_row()).branch_id;
$$;

CREATE OR REPLACE FUNCTION has_permission(p_key TEXT)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(
    (
      SELECT o.allowed
      FROM employee_permission_overrides o
      WHERE o.employee_id = current_employee_id()
        AND o.permission_key = p_key
        AND o.archived_at IS NULL
      LIMIT 1
    ),
    EXISTS (
      SELECT 1
      FROM employees e
      JOIN role_permissions rp
        ON rp.org_id = e.org_id
       AND rp.role_id = e.role_id
      WHERE e.id = current_employee_id()
        AND rp.permission_key = p_key
        AND rp.archived_at IS NULL
    )
  );
$$;

-- =============================================================================
-- Enable RLS & Create Scoped SELECT Policies (No Direct Writes)
-- =============================================================================

DO $$
DECLARE
  tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY[
    'org_sync_counters',
    'processed_operations',
    'organizations',
    'branches',
    'devices',
    'roles',
    'role_permissions',
    'employees',
    'employee_permission_overrides',
    'product_categories',
    'products',
    'product_variants',
    'physical_units',
    'stock_movements',
    'customers',
    'orders',
    'order_lines',
    'order_line_piece_checks',
    'unit_conflicts',
    'tailoring_jobs',
    'laundry_jobs',
    'cash_sessions',
    'payments',
    'attachments'
  ]
  LOOP
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY;', tbl);
    EXECUTE format('REVOKE INSERT, UPDATE, DELETE ON TABLE %I FROM authenticated, anon;', tbl);
  END LOOP;
END $$;

-- Shared org-wide reference tables
CREATE POLICY organizations_read ON organizations
  FOR SELECT TO authenticated USING (id = current_org_id());

CREATE POLICY branches_read ON branches
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY devices_read ON devices
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY roles_read ON roles
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY role_permissions_read ON role_permissions
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY employees_read ON employees
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY employee_overrides_read ON employee_permission_overrides
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY categories_read ON product_categories
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY products_read ON products
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY variants_read ON product_variants
  FOR SELECT TO authenticated USING (org_id = current_org_id());

CREATE POLICY customers_read ON customers
  FOR SELECT TO authenticated USING (org_id = current_org_id());

-- Branch-scoped operational tables (all branches if can_view_all_branches)
CREATE POLICY physical_units_read ON physical_units
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY stock_movements_read ON stock_movements
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY orders_read ON orders
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY order_lines_read ON order_lines
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY piece_checks_read ON order_line_piece_checks
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY unit_conflicts_read ON unit_conflicts
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY tailoring_jobs_read ON tailoring_jobs
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY laundry_jobs_read ON laundry_jobs
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY cash_sessions_read ON cash_sessions
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY payments_read ON payments
  FOR SELECT TO authenticated
  USING (org_id = current_org_id() AND (branch_id = current_branch_id() OR has_permission('can_view_all_branches')));

CREATE POLICY attachments_read ON attachments
  FOR SELECT TO authenticated
  USING (
    org_id = current_org_id()
    AND CASE
      WHEN owner_type = 'employee' THEN has_permission('can_manage_employees')
      WHEN owner_type = 'customer' AND purpose IN ('national_id_front', 'national_id_back')
        THEN has_permission('can_view_customer_ids')
      ELSE (
        branch_id IS NULL
        OR branch_id = current_branch_id()
        OR has_permission('can_view_all_branches')
      )
    END
  );

-- =============================================================================
-- File Storage (Backblaze B2 — No Supabase Storage Bucket)
-- =============================================================================
-- Private buckets: 'five-star-ids' (customer & employee IDs) and
-- 'five-star-files' (products, invoices, damage/job photos).
-- Uploads and downloads use short-lived presigned URLs issued by a Supabase
-- Edge Function after checking auth, org_id, branch scope, and permissions
-- ('can_manage_employees' for employee IDs; 'can_view_customer_ids' for
-- customer IDs). Keep B2 application keys in Supabase Secrets only.

