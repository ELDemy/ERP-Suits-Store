-- Five Star ERP — Migration 0006: Explicit SELECT grants for authenticated role
-- On Supabase projects without default table grants, RLS SELECT policies alone
-- are not enough — PostgREST returns 42501 ("permission denied for table ...")
-- unless `authenticated` holds SELECT privilege.
--
-- Security model preserved:
--   * Grants SELECT ONLY to `authenticated` on the 22 synced client-readable tables.
--   * Row-level access remains strictly enforced by RLS policies from 0002.
--   * Direct INSERT/UPDATE/DELETE stay revoked (mutations go through SECURITY DEFINER RPCs).
--   * Server-only `org_sync_counters` and `processed_operations` remain inaccessible to clients.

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
    'attachments'
  ]
  LOOP
    EXECUTE format('GRANT SELECT ON TABLE public.%I TO authenticated;', tbl);
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon;', tbl);
    EXECUTE format('REVOKE INSERT, UPDATE, DELETE ON TABLE public.%I FROM authenticated;', tbl);
  END LOOP;
END $$;

