-- Five Star ERP — Migration 0009: Read-only other-branch available unit counts
--
-- Lets ALL authenticated employees in an organization check how many available
-- units of a variant exist at other active branches without weakening branch
-- RLS on physical_units, orders, payments, or customers.
--
-- Security model:
--   * Strictly org-scoped via current_org_id() (rejects unauthenticated callers).
--   * Returns aggregated counts ONLY: (branch_id, branch_name, available_count).
--   * Never exposes barcodes, orders, customer details, or cashbox data.
--   * Excludes units that are currently handed out on an active rental line.

CREATE OR REPLACE FUNCTION public.get_other_branch_unit_counts(
  p_variant_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_branch_id UUID := current_branch_id();
BEGIN
  IF v_org_id IS NULL THEN
    RAISE EXCEPTION 'unauthorized';
  END IF;

  RETURN COALESCE(
    (
      SELECT jsonb_agg(
        jsonb_build_object(
          'branch_id', b.id,
          'branch_name', b.name,
          'available_count', COALESCE(counts.available_count, 0)
        )
        ORDER BY b.branch_num ASC, b.name ASC
      )
      FROM branches b
      LEFT JOIN (
        SELECT u.branch_id, COUNT(*)::int AS available_count
        FROM physical_units u
        WHERE u.org_id = v_org_id
          AND u.variant_id = p_variant_id
          AND u.status = 'available'
          AND u.archived_at IS NULL
          AND NOT EXISTS (
            SELECT 1
            FROM order_lines ol
            WHERE ol.org_id = v_org_id
              AND ol.physical_unit_id = u.id
              AND ol.stage = 'handed_over'
              AND ol.archived_at IS NULL
          )
        GROUP BY u.branch_id
      ) counts ON counts.branch_id = b.id
      WHERE b.org_id = v_org_id
        AND b.id <> v_branch_id
        AND b.is_active = true
        AND b.archived_at IS NULL
    ),
    '[]'::jsonb
  );
END;
$$;

REVOKE ALL ON FUNCTION public.get_other_branch_unit_counts(UUID) FROM anon;
GRANT EXECUTE ON FUNCTION public.get_other_branch_unit_counts(UUID) TO authenticated;

