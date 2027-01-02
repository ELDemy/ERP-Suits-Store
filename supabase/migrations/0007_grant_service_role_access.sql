-- Five Star ERP — Migration 0007: Explicit table & function grants for service_role
-- Mirrors 0006_grant_authenticated_select.sql for server-side Edge Functions
-- (`username-login`, `storage-presign`, `admin-reset-staff-password`).
--
-- On Supabase projects without default table grants, `service_role` still needs
-- SQL privileges — otherwise Edge Functions fail with 42501
-- ("permission denied for table employees").
--
-- Security model preserved:
--   * `service_role` is strictly server-side (Edge Functions / admin only).
--   * `anon` remains revoked on all tables.
--   * `authenticated` remains SELECT-only (mutations go through SECURITY DEFINER RPCs).

GRANT USAGE ON SCHEMA public TO service_role;

DO $$
DECLARE
  tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY[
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
    'attachments',
    'org_sync_counters',
    'processed_operations'
  ]
  LOOP
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.%I TO service_role;', tbl);
  END LOOP;
END $$;

GRANT EXECUTE ON FUNCTION public.next_sync_seq(UUID) TO service_role;

