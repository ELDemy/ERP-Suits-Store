-- Five Star ERP — Migration 0008: Minimal synced product_colors catalog
-- + sync fixes for product/variant edits & soft-archiving.
--
-- Security model matches 0002/0006/0007:
--   * RLS enabled; authenticated has SELECT only (mutations via SECURITY DEFINER RPCs).
--   * anon revoked; service_role retains full server-side access.

-- =============================================================================
-- Table: product_colors
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.product_colors (
  id          UUID PRIMARY KEY,
  org_id      UUID NOT NULL REFERENCES public.organizations(id),
  name        TEXT NOT NULL,
  name_search TEXT NOT NULL,
  code        TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  edited_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  archived_at TIMESTAMPTZ,
  sync_seq    BIGINT NOT NULL DEFAULT 0,
  created_by  UUID,
  updated_by  UUID,
  device_id   UUID,
  UNIQUE (org_id, name_search)
);

CREATE INDEX IF NOT EXISTS idx_product_colors_org_sync
  ON public.product_colors (org_id, sync_seq);

ALTER TABLE public.product_colors ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS product_colors_read ON public.product_colors;
CREATE POLICY product_colors_read ON public.product_colors
  FOR SELECT TO authenticated
  USING (org_id = current_org_id());

GRANT SELECT ON TABLE public.product_colors TO authenticated;
REVOKE ALL ON TABLE public.product_colors FROM anon;
REVOKE INSERT, UPDATE, DELETE ON TABLE public.product_colors FROM authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.product_colors TO service_role;

-- =============================================================================
-- RPC: upsert_product_color
-- =============================================================================

CREATE OR REPLACE FUNCTION public.upsert_product_color(
  p_operation_id UUID,
  p_payload JSONB
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO product_colors (
    id, org_id, name, name_search, code,
    created_at, edited_at, archived_at, sync_seq,
    created_by, updated_by, device_id
  ) VALUES (
    (p_payload->>'id')::uuid,
    v_org_id,
    p_payload->>'name',
    p_payload->>'name_search',
    p_payload->>'code',
    COALESCE((p_payload->>'created_at')::timestamptz, v_edited),
    v_edited,
    (p_payload->>'archived_at')::timestamptz,
    v_seq,
    (p_payload->>'created_by')::uuid,
    (p_payload->>'updated_by')::uuid,
    (p_payload->>'device_id')::uuid
  )
  ON CONFLICT (org_id, name_search) DO UPDATE SET
    name = CASE WHEN EXCLUDED.edited_at >= product_colors.edited_at THEN EXCLUDED.name ELSE product_colors.name END,
    code = CASE WHEN EXCLUDED.edited_at >= product_colors.edited_at THEN COALESCE(EXCLUDED.code, product_colors.code) ELSE product_colors.code END,
    archived_at = CASE WHEN EXCLUDED.edited_at >= product_colors.edited_at THEN EXCLUDED.archived_at ELSE product_colors.archived_at END,
    edited_at = GREATEST(product_colors.edited_at, EXCLUDED.edited_at),
    updated_by = CASE WHEN EXCLUDED.edited_at >= product_colors.edited_at THEN EXCLUDED.updated_by ELSE product_colors.updated_by END,
    device_id = CASE WHEN EXCLUDED.edited_at >= product_colors.edited_at THEN EXCLUDED.device_id ELSE product_colors.device_id END,
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_product_color', v_result);
  RETURN v_result;
END;
$$;

-- =============================================================================
-- Update upsert_product & upsert_product_variant to propagate all edits & archives
-- =============================================================================

CREATE OR REPLACE FUNCTION public.upsert_product(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO products (
    id, org_id, category_id, name, name_search, brand, description, is_rentable,
    purchase_price, wholesale_price, sale_price, rental_price, default_deposit,
    created_at, edited_at, archived_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, (p_payload->>'category_id')::uuid,
    p_payload->>'name', p_payload->>'name_search',
    p_payload->>'brand', p_payload->>'description',
    COALESCE((p_payload->>'is_rentable')::boolean, false),
    COALESCE((p_payload->>'purchase_price')::bigint, 0),
    (p_payload->>'wholesale_price')::bigint,
    COALESCE((p_payload->>'sale_price')::bigint, 0),
    (p_payload->>'rental_price')::bigint,
    (p_payload->>'default_deposit')::bigint,
    v_edited, v_edited, (p_payload->>'archived_at')::timestamptz, v_seq
  )
  ON CONFLICT (id) DO UPDATE SET
    category_id = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.category_id ELSE products.category_id END,
    name = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.name ELSE products.name END,
    name_search = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.name_search ELSE products.name_search END,
    brand = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.brand ELSE products.brand END,
    description = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.description ELSE products.description END,
    is_rentable = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.is_rentable ELSE products.is_rentable END,
    purchase_price = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.purchase_price ELSE products.purchase_price END,
    wholesale_price = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.wholesale_price ELSE products.wholesale_price END,
    sale_price = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.sale_price ELSE products.sale_price END,
    rental_price = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.rental_price ELSE products.rental_price END,
    default_deposit = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.default_deposit ELSE products.default_deposit END,
    archived_at = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.archived_at ELSE products.archived_at END,
    edited_at = GREATEST(products.edited_at, EXCLUDED.edited_at),
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_product', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION public.upsert_product_variant(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO product_variants (
    id, org_id, product_id, color, size, sku, low_stock_threshold,
    created_at, edited_at, archived_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, (p_payload->>'product_id')::uuid,
    p_payload->>'color', p_payload->>'size', p_payload->>'sku',
    (p_payload->>'low_stock_threshold')::int,
    v_edited, v_edited, (p_payload->>'archived_at')::timestamptz, v_seq
  )
  ON CONFLICT (id) DO UPDATE SET
    color = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.color ELSE product_variants.color END,
    size = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.size ELSE product_variants.size END,
    sku = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.sku ELSE product_variants.sku END,
    low_stock_threshold = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.low_stock_threshold ELSE product_variants.low_stock_threshold END,
    archived_at = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.archived_at ELSE product_variants.archived_at END,
    edited_at = GREATEST(product_variants.edited_at, EXCLUDED.edited_at),
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_product_variant', v_result);
  RETURN v_result;
END;
$$;

-- =============================================================================
-- Update pull_changes to include product_colors
-- =============================================================================

CREATE OR REPLACE FUNCTION public.pull_changes(
  p_last_pulled_seq BIGINT,
  p_branch_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_can_all BOOLEAN := has_permission('can_view_all_branches');
  v_branch UUID := COALESCE(p_branch_id, current_branch_id());
  v_up_to BIGINT;
BEGIN
  IF v_org_id IS NULL THEN
    RAISE EXCEPTION 'unauthorized';
  END IF;

  SELECT last_seq INTO v_up_to
  FROM org_sync_counters
  WHERE org_id = v_org_id
  FOR SHARE;
  v_up_to := COALESCE(v_up_to, 0);

  RETURN jsonb_build_object(
    'up_to_seq', v_up_to,
    'organizations', COALESCE((SELECT jsonb_agg(t) FROM organizations t WHERE t.id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'branches', COALESCE((SELECT jsonb_agg(t) FROM branches t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'roles', COALESCE((SELECT jsonb_agg(t) FROM roles t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'role_permissions', COALESCE((SELECT jsonb_agg(t) FROM role_permissions t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'employees', COALESCE((SELECT jsonb_agg(t) FROM employees t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'product_categories', COALESCE((SELECT jsonb_agg(t) FROM product_categories t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'product_colors', COALESCE((SELECT jsonb_agg(t) FROM product_colors t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'products', COALESCE((SELECT jsonb_agg(t) FROM products t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'product_variants', COALESCE((SELECT jsonb_agg(t) FROM product_variants t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'customers', COALESCE((SELECT jsonb_agg(t) FROM customers t WHERE t.org_id = v_org_id AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'physical_units', COALESCE((SELECT jsonb_agg(t) FROM physical_units t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'stock_movements', COALESCE((SELECT jsonb_agg(t) FROM stock_movements t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'orders', COALESCE((SELECT jsonb_agg(t) FROM orders t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'order_lines', COALESCE((SELECT jsonb_agg(t) FROM order_lines t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'order_line_piece_checks', COALESCE((SELECT jsonb_agg(t) FROM order_line_piece_checks t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'unit_conflicts', COALESCE((SELECT jsonb_agg(t) FROM unit_conflicts t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'tailoring_jobs', COALESCE((SELECT jsonb_agg(t) FROM tailoring_jobs t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'laundry_jobs', COALESCE((SELECT jsonb_agg(t) FROM laundry_jobs t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'cash_sessions', COALESCE((SELECT jsonb_agg(t) FROM cash_sessions t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'payments', COALESCE((SELECT jsonb_agg(t) FROM payments t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb),
    'attachments', COALESCE((SELECT jsonb_agg(t) FROM attachments t WHERE t.org_id = v_org_id AND (v_can_all OR t.branch_id IS NULL OR t.branch_id = v_branch) AND t.sync_seq > p_last_pulled_seq AND t.sync_seq <= v_up_to), '[]'::jsonb)
  );
END;
$$;

