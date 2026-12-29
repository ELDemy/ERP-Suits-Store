-- Five Star ERP — Slice 3 Migration 0003: Transactional Sync & Write RPCs
-- Rules enforced:
--   * Every write runs in a single ACID transaction via SECURITY DEFINER RPC.
--   * Idempotency via processed_operations(operation_id).
--   * Unique sync_seq per mutated row via org_sync_counters FOR UPDATE.
--   * Delta pull reads up_to via org_sync_counters FOR SHARE.
--   * LWW compares raw client device edited_at; rejected older edits bump sync_seq
--     so the losing device pulls the winner back on next delta sync.
--   * Concurrent unit overlaps/double-sales KEEP BOTH orders and insert canonical
--     pairs into unit_conflicts (order_line_a_id < order_line_b_id).
--   * physical_units.barcode uses hard UNIQUE (org_id, barcode).

-- =============================================================================
-- Internal Helpers
-- =============================================================================

CREATE OR REPLACE FUNCTION next_sync_seq(p_org_id UUID)
RETURNS BIGINT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_seq BIGINT;
BEGIN
  INSERT INTO org_sync_counters (org_id, last_seq)
  VALUES (p_org_id, 1)
  ON CONFLICT (org_id) DO UPDATE
    SET last_seq = org_sync_counters.last_seq + 1
  RETURNING last_seq INTO v_seq;
  RETURN v_seq;
END;
$$;

CREATE OR REPLACE FUNCTION check_processed_op(p_operation_id UUID)
RETURNS JSONB
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT result_json FROM processed_operations WHERE operation_id = p_operation_id;
$$;

CREATE OR REPLACE FUNCTION record_processed_op(
  p_operation_id UUID,
  p_org_id UUID,
  p_rpc_name TEXT,
  p_result JSONB
)
RETURNS VOID
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  INSERT INTO processed_operations (operation_id, org_id, rpc_name, result_json)
  VALUES (p_operation_id, p_org_id, p_rpc_name, COALESCE(p_result, '{}'::jsonb))
  ON CONFLICT (operation_id) DO NOTHING;
$$;

CREATE OR REPLACE FUNCTION detect_unit_conflicts(p_org_id UUID, p_line_id UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_line order_lines%ROWTYPE;
  v_order orders%ROWTYPE;
  v_other RECORD;
  v_a UUID;
  v_b UUID;
  v_conflict_type TEXT;
BEGIN
  SELECT * INTO v_line FROM order_lines WHERE org_id = p_org_id AND id = p_line_id;
  IF NOT FOUND OR v_line.physical_unit_id IS NULL OR v_line.stage = 'cancelled' THEN
    RETURN;
  END IF;

  SELECT * INTO v_order FROM orders WHERE org_id = p_org_id AND id = v_line.order_id;
  IF v_order.order_type = 'service' THEN
    RETURN;
  END IF;

  FOR v_other IN
    SELECT ol.*, o.order_type
    FROM order_lines ol
    JOIN orders o ON o.org_id = ol.org_id AND o.id = ol.order_id
    WHERE ol.org_id = p_org_id
      AND ol.physical_unit_id = v_line.physical_unit_id
      AND ol.id <> v_line.id
      AND ol.stage <> 'cancelled'
      AND o.order_type <> 'service'
  LOOP
    IF v_order.order_type = 'sale' AND v_other.order_type = 'sale' THEN
      v_conflict_type := 'double_sale';
    ELSIF v_order.order_type = 'rental' AND v_other.order_type = 'rental' THEN
      IF v_line.blocked_from IS NULL OR v_line.blocked_to IS NULL
         OR v_other.blocked_from IS NULL OR v_other.blocked_to IS NULL THEN
        CONTINUE;
      END IF;
      -- Inclusive <= check (no same-day rental turnaround)
      IF NOT (v_line.blocked_from <= v_other.blocked_to AND v_other.blocked_from <= v_line.blocked_to) THEN
        CONTINUE;
      END IF;
      v_conflict_type := 'rental_overlap';
    ELSE
      v_conflict_type := 'rent_vs_sale';
    END IF;

    IF v_line.id < v_other.id THEN
      v_a := v_line.id; v_b := v_other.id;
    ELSE
      v_a := v_other.id; v_b := v_line.id;
    END IF;

    INSERT INTO unit_conflicts (
      id, org_id, branch_id, physical_unit_id, conflict_type,
      order_line_a_id, order_line_b_id, status, sync_seq
    )
    VALUES (
      gen_random_uuid(), p_org_id, v_line.branch_id, v_line.physical_unit_id,
      v_conflict_type, v_a, v_b, 'open', next_sync_seq(p_org_id)
    )
    ON CONFLICT (org_id, order_line_a_id, order_line_b_id) DO UPDATE
      SET conflict_type = EXCLUDED.conflict_type,
          status = 'open',
          edited_at = now(),
          sync_seq = next_sync_seq(p_org_id);
  END LOOP;
END;
$$;

-- =============================================================================
-- Device Provisioning (Sequential org-wide device_num 00..99)
-- =============================================================================

CREATE OR REPLACE FUNCTION register_device(
  p_device_id UUID,
  p_name TEXT,
  p_platform TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_existing devices%ROWTYPE;
  v_next_num INT;
BEGIN
  IF v_org_id IS NULL THEN
    RAISE EXCEPTION 'unauthorized';
  END IF;

  SELECT * INTO v_existing FROM devices WHERE id = p_device_id AND org_id = v_org_id;
  IF FOUND THEN
    RETURN to_jsonb(v_existing);
  END IF;

  PERFORM 1 FROM organizations WHERE id = v_org_id FOR UPDATE;
  SELECT COALESCE(MAX(device_num), 0) + 1 INTO v_next_num
  FROM devices
  WHERE org_id = v_org_id;

  IF v_next_num > 99 THEN
    RAISE EXCEPTION 'device_num_limit_exceeded';
  END IF;

  INSERT INTO devices (id, org_id, device_num, name, platform)
  VALUES (p_device_id, v_org_id, v_next_num, p_name, p_platform)
  RETURNING * INTO v_existing;

  RETURN to_jsonb(v_existing);
END;
$$;

-- =============================================================================
-- Scoped Delta Pull (FOR SHARE prevents skipping concurrent writes)
-- =============================================================================

CREATE OR REPLACE FUNCTION pull_changes(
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

-- =============================================================================
-- Customers RPCs
-- =============================================================================

CREATE OR REPLACE FUNCTION upsert_customer(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_id UUID := (p_payload->>'id')::uuid;
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_existing customers%ROWTYPE;
  v_result JSONB;
  v_seq BIGINT;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  SELECT * INTO v_existing FROM customers WHERE id = v_id AND org_id = v_org_id;

  IF NOT FOUND THEN
    INSERT INTO customers (
      id, org_id, name, name_search, primary_phone, secondary_phone,
      notes, measurements_json, promo_consent,
      created_at, edited_at, sync_seq, created_by, updated_by, device_id
    ) VALUES (
      v_id, v_org_id, p_payload->>'name', p_payload->>'name_search',
      p_payload->>'primary_phone', p_payload->>'secondary_phone',
      p_payload->>'notes', p_payload->>'measurements_json',
      COALESCE((p_payload->>'promo_consent')::boolean, false),
      COALESCE((p_payload->>'created_at')::timestamptz, v_edited), v_edited, v_seq,
      (p_payload->>'created_by')::uuid, (p_payload->>'updated_by')::uuid,
      (p_payload->>'device_id')::uuid
    );
    v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  ELSIF v_edited >= v_existing.edited_at THEN
    UPDATE customers SET
      name = p_payload->>'name',
      name_search = p_payload->>'name_search',
      primary_phone = p_payload->>'primary_phone',
      secondary_phone = p_payload->>'secondary_phone',
      notes = p_payload->>'notes',
      measurements_json = p_payload->>'measurements_json',
      promo_consent = COALESCE((p_payload->>'promo_consent')::boolean, promo_consent),
      edited_at = v_edited,
      sync_seq = v_seq,
      updated_by = (p_payload->>'updated_by')::uuid,
      device_id = (p_payload->>'device_id')::uuid
    WHERE id = v_id AND org_id = v_org_id;
    v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  ELSE
    -- Rejected older edit: bump sync_seq so losing device pulls winner back.
    UPDATE customers SET sync_seq = v_seq WHERE id = v_id AND org_id = v_org_id;
    v_result := jsonb_build_object('applied', false, 'sync_seq', v_seq);
  END IF;

  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_customer', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION archive_customer(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  UPDATE customers SET
    archived_at = (p_payload->>'archived_at')::timestamptz,
    edited_at = (p_payload->>'edited_at')::timestamptz,
    updated_by = (p_payload->>'updated_by')::uuid,
    sync_seq = v_seq
  WHERE id = (p_payload->>'id')::uuid
    AND org_id = v_org_id
    AND edited_at <= (p_payload->>'edited_at')::timestamptz;

  v_result := jsonb_build_object('applied', FOUND, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'archive_customer', v_result);
  RETURN v_result;
END;
$$;

-- =============================================================================
-- Catalog & Physical Units RPCs
-- =============================================================================

CREATE OR REPLACE FUNCTION upsert_product_category(p_operation_id UUID, p_payload JSONB)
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
  INSERT INTO product_categories (
    id, org_id, name_ar, name_en, code_prefix, piece_checklist_json,
    created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, p_payload->>'name_ar', p_payload->>'name_en',
    p_payload->>'code_prefix', COALESCE(p_payload->>'piece_checklist_json', '[]'),
    v_edited, v_edited, v_seq
  )
  ON CONFLICT (id) DO UPDATE SET
    name_ar = CASE WHEN EXCLUDED.edited_at >= product_categories.edited_at THEN EXCLUDED.name_ar ELSE product_categories.name_ar END,
    name_en = CASE WHEN EXCLUDED.edited_at >= product_categories.edited_at THEN EXCLUDED.name_en ELSE product_categories.name_en END,
    code_prefix = CASE WHEN EXCLUDED.edited_at >= product_categories.edited_at THEN EXCLUDED.code_prefix ELSE product_categories.code_prefix END,
    piece_checklist_json = CASE WHEN EXCLUDED.edited_at >= product_categories.edited_at THEN EXCLUDED.piece_checklist_json ELSE product_categories.piece_checklist_json END,
    edited_at = GREATEST(product_categories.edited_at, EXCLUDED.edited_at),
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_product_category', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION upsert_product(p_operation_id UUID, p_payload JSONB)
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
    id, org_id, category_id, name, name_search, is_rentable,
    purchase_price, wholesale_price, sale_price, rental_price, default_deposit,
    created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, (p_payload->>'category_id')::uuid,
    p_payload->>'name', p_payload->>'name_search',
    COALESCE((p_payload->>'is_rentable')::boolean, false),
    COALESCE((p_payload->>'purchase_price')::bigint, 0),
    (p_payload->>'wholesale_price')::bigint,
    COALESCE((p_payload->>'sale_price')::bigint, 0),
    (p_payload->>'rental_price')::bigint,
    (p_payload->>'default_deposit')::bigint,
    v_edited, v_edited, v_seq
  )
  ON CONFLICT (id) DO UPDATE SET
    name = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.name ELSE products.name END,
    name_search = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.name_search ELSE products.name_search END,
    sale_price = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.sale_price ELSE products.sale_price END,
    rental_price = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.rental_price ELSE products.rental_price END,
    purchase_price = CASE WHEN EXCLUDED.edited_at >= products.edited_at THEN EXCLUDED.purchase_price ELSE products.purchase_price END,
    edited_at = GREATEST(products.edited_at, EXCLUDED.edited_at),
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_product', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION upsert_product_variant(p_operation_id UUID, p_payload JSONB)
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
    created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, (p_payload->>'product_id')::uuid,
    p_payload->>'color', p_payload->>'size', p_payload->>'sku',
    (p_payload->>'low_stock_threshold')::int,
    v_edited, v_edited, v_seq
  )
  ON CONFLICT (id) DO UPDATE SET
    color = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.color ELSE product_variants.color END,
    size = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.size ELSE product_variants.size END,
    sku = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.sku ELSE product_variants.sku END,
    low_stock_threshold = CASE WHEN EXCLUDED.edited_at >= product_variants.edited_at THEN EXCLUDED.low_stock_threshold ELSE product_variants.low_stock_threshold END,
    edited_at = GREATEST(product_variants.edited_at, EXCLUDED.edited_at),
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_product_variant', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION create_physical_unit(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_unit_seq BIGINT;
  v_mov_seq BIGINT;
  v_now TIMESTAMPTZ := (p_payload->>'created_at')::timestamptz;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_unit_seq := next_sync_seq(v_org_id);
  INSERT INTO physical_units (
    id, org_id, variant_id, branch_id, barcode, status, condition_note,
    created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, (p_payload->>'variant_id')::uuid,
    (p_payload->>'branch_id')::uuid, p_payload->>'barcode',
    COALESCE(p_payload->>'status', 'available'), p_payload->>'condition_note',
    v_now, v_now, v_unit_seq
  );

  v_mov_seq := next_sync_seq(v_org_id);
  INSERT INTO stock_movements (
    id, org_id, branch_id, physical_unit_id, reason, note,
    created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'movement_id')::uuid, v_org_id, (p_payload->>'branch_id')::uuid,
    (p_payload->>'id')::uuid, 'purchase_receipt', p_payload->>'condition_note',
    v_now, v_now, v_mov_seq
  );

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_mov_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'create_physical_unit', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION change_unit_status(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_unit physical_units%ROWTYPE;
  v_unit_seq BIGINT;
  v_mov_seq BIGINT;
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  SELECT * INTO v_unit FROM physical_units
  WHERE id = (p_payload->>'physical_unit_id')::uuid AND org_id = v_org_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'unit_not_found'; END IF;

  v_unit_seq := next_sync_seq(v_org_id);
  UPDATE physical_units SET
    status = p_payload->>'status',
    condition_note = COALESCE(p_payload->>'note', condition_note),
    edited_at = v_edited,
    sync_seq = v_unit_seq
  WHERE id = v_unit.id AND org_id = v_org_id;

  v_mov_seq := next_sync_seq(v_org_id);
  INSERT INTO stock_movements (
    id, org_id, branch_id, physical_unit_id, reason, order_line_id, note,
    created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'movement_id')::uuid, v_org_id, v_unit.branch_id,
    v_unit.id, p_payload->>'reason', (p_payload->>'order_line_id')::uuid,
    p_payload->>'note', v_edited, v_edited, v_mov_seq
  );

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_mov_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'change_unit_status', v_result);
  RETURN v_result;
END;
$$;

-- =============================================================================
-- Orders, Handover, Return, Cancel RPCs
-- =============================================================================

CREATE OR REPLACE FUNCTION create_order(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_order_id UUID := (p_payload->>'order_id')::uuid;
  v_created TIMESTAMPTZ := (p_payload->>'created_at')::timestamptz;
  v_line JSONB;
  v_line_id UUID;
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO orders (
    id, org_id, branch_id, customer_id, order_type, invoice_number,
    paper_invoice_ref, subtotal, discount_type, discount_value,
    discount_amount, total_amount, status, created_at, edited_at, sync_seq
  ) VALUES (
    v_order_id, v_org_id, (p_payload->>'branch_id')::uuid,
    (p_payload->>'customer_id')::uuid, p_payload->>'order_type',
    p_payload->>'invoice_number', p_payload->>'paper_invoice_ref',
    (p_payload->>'subtotal')::bigint, p_payload->>'discount_type',
    (p_payload->>'discount_value')::bigint,
    COALESCE((p_payload->>'discount_amount')::bigint, 0),
    (p_payload->>'total_amount')::bigint, 'active',
    v_created, v_created, v_seq
  );

  FOR v_line IN SELECT * FROM jsonb_array_elements(COALESCE(p_payload->'lines', '[]'::jsonb))
  LOOP
    v_line_id := (v_line->>'id')::uuid;
    v_seq := next_sync_seq(v_org_id);
    INSERT INTO order_lines (
      id, org_id, branch_id, order_id, physical_unit_id, service_description,
      unit_price, security_deposit, stage, fitting_date, handover_date,
      return_due_date, blocked_from, blocked_to, created_at, edited_at, sync_seq
    ) VALUES (
      v_line_id, v_org_id, (p_payload->>'branch_id')::uuid, v_order_id,
      (v_line->>'physical_unit_id')::uuid, v_line->>'service_description',
      (v_line->>'unit_price')::bigint, COALESCE((v_line->>'security_deposit')::bigint, 0),
      'booked', (v_line->>'fitting_date')::date, (v_line->>'handover_date')::date,
      (v_line->>'return_due_date')::date, (v_line->>'blocked_from')::date,
      (v_line->>'blocked_to')::date, v_created, v_created, v_seq
    );
    PERFORM detect_unit_conflicts(v_org_id, v_line_id);
  END LOOP;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'create_order', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION hand_over_order_line(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  UPDATE order_lines SET
    stage = 'handed_over',
    security_deposit = COALESCE((p_payload->>'security_deposit')::bigint, security_deposit),
    handover_done_at = (p_payload->>'handover_done_at')::timestamptz,
    handover_by = (p_payload->>'handover_by')::uuid,
    edited_at = (p_payload->>'edited_at')::timestamptz,
    sync_seq = v_seq
  WHERE id = (p_payload->>'order_line_id')::uuid AND org_id = v_org_id;

  v_result := jsonb_build_object('applied', FOUND, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'hand_over_order_line', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION return_order_line(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  UPDATE order_lines SET
    stage = 'returned',
    damage_fee = COALESCE((p_payload->>'damage_fee')::bigint, 0),
    return_done_at = (p_payload->>'return_done_at')::timestamptz,
    return_by = (p_payload->>'return_by')::uuid,
    edited_at = (p_payload->>'edited_at')::timestamptz,
    sync_seq = v_seq
  WHERE id = (p_payload->>'order_line_id')::uuid AND org_id = v_org_id;

  v_result := jsonb_build_object('applied', FOUND, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'return_order_line', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION cancel_order(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_order_id UUID := (p_payload->>'order_id')::uuid;
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  UPDATE orders SET
    status = 'cancelled',
    cancel_reason = p_payload->>'cancel_reason',
    cancelled_at = (p_payload->>'cancelled_at')::timestamptz,
    cancelled_by = (p_payload->>'cancelled_by')::uuid,
    edited_at = v_edited,
    sync_seq = v_seq
  WHERE id = v_order_id AND org_id = v_org_id;

  UPDATE order_lines SET
    stage = 'cancelled',
    edited_at = v_edited,
    sync_seq = next_sync_seq(v_org_id)
  WHERE order_id = v_order_id AND org_id = v_org_id;

  -- Close any open conflicts involving the cancelled order lines.
  UPDATE unit_conflicts SET
    status = 'resolved',
    resolved_at = v_edited,
    resolution_note = 'order_cancelled',
    sync_seq = next_sync_seq(v_org_id)
  WHERE org_id = v_org_id
    AND status = 'open'
    AND (
      order_line_a_id IN (SELECT id FROM order_lines WHERE order_id = v_order_id)
      OR order_line_b_id IN (SELECT id FROM order_lines WHERE order_id = v_order_id)
    );

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'cancel_order', v_result);
  RETURN v_result;
END;
$$;

-- =============================================================================
-- Payments, Cashbox, Workshop & Attachments RPCs
-- =============================================================================

CREATE OR REPLACE FUNCTION record_payment(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_recorded TIMESTAMPTZ := (p_payload->>'recorded_at')::timestamptz;
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO payments (
    id, org_id, branch_id, order_id, order_line_id, cash_session_id,
    kind, method, amount, is_reversal, reverses_payment_id,
    reference, note, recorded_at, created_at, edited_at, sync_seq, created_by
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, (p_payload->>'branch_id')::uuid,
    (p_payload->>'order_id')::uuid, (p_payload->>'order_line_id')::uuid,
    (p_payload->>'cash_session_id')::uuid, p_payload->>'kind',
    p_payload->>'method', (p_payload->>'amount')::bigint,
    COALESCE((p_payload->>'is_reversal')::boolean, false),
    (p_payload->>'reverses_payment_id')::uuid,
    p_payload->>'reference', p_payload->>'note',
    v_recorded, v_recorded, v_recorded, v_seq,
    (p_payload->>'created_by')::uuid
  );

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'record_payment', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION open_cash_session(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_opened TIMESTAMPTZ := (p_payload->>'opened_at')::timestamptz;
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO cash_sessions (
    id, org_id, branch_id, employee_id, opened_at, opening_cash,
    status, created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, (p_payload->>'branch_id')::uuid,
    (p_payload->>'employee_id')::uuid, v_opened,
    COALESCE((p_payload->>'opening_cash')::bigint, 0),
    'open', v_opened, v_opened, v_seq
  );

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'open_cash_session', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION close_cash_session(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  UPDATE cash_sessions SET
    closed_at = (p_payload->>'closed_at')::timestamptz,
    expected_cash = (p_payload->>'expected_cash')::bigint,
    actual_cash = (p_payload->>'actual_cash')::bigint,
    diff_amount = (p_payload->>'diff_amount')::bigint,
    status = 'closed',
    diff_note = p_payload->>'diff_note',
    edited_at = (p_payload->>'edited_at')::timestamptz,
    updated_by = (p_payload->>'updated_by')::uuid,
    sync_seq = v_seq
  WHERE id = (p_payload->>'id')::uuid AND org_id = v_org_id;

  v_result := jsonb_build_object('applied', FOUND, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'close_cash_session', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION approve_cash_difference(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;
  IF NOT has_permission('can_approve_cash_difference') THEN
    RAISE EXCEPTION 'forbidden';
  END IF;

  v_seq := next_sync_seq(v_org_id);
  UPDATE cash_sessions SET
    diff_approved_by = (p_payload->>'diff_approved_by')::uuid,
    diff_approved_at = (p_payload->>'diff_approved_at')::timestamptz,
    diff_note = COALESCE(p_payload->>'diff_note', diff_note),
    edited_at = (p_payload->>'edited_at')::timestamptz,
    sync_seq = v_seq
  WHERE id = (p_payload->>'id')::uuid AND org_id = v_org_id;

  v_result := jsonb_build_object('applied', FOUND, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'approve_cash_difference', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION upsert_tailoring_job(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO tailoring_jobs (
    id, org_id, branch_id, order_line_id, physical_unit_id, customer_id,
    send_date, expected_return_date, cost, created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, current_branch_id(),
    (p_payload->>'order_line_id')::uuid, (p_payload->>'physical_unit_id')::uuid,
    (p_payload->>'customer_id')::uuid, (p_payload->>'send_date')::date,
    (p_payload->>'expected_return_date')::date, COALESCE((p_payload->>'cost')::bigint, 0),
    v_edited, v_edited, v_seq
  )
  ON CONFLICT (id) DO UPDATE SET
    send_date = CASE WHEN EXCLUDED.edited_at >= tailoring_jobs.edited_at THEN EXCLUDED.send_date ELSE tailoring_jobs.send_date END,
    expected_return_date = CASE WHEN EXCLUDED.edited_at >= tailoring_jobs.edited_at THEN EXCLUDED.expected_return_date ELSE tailoring_jobs.expected_return_date END,
    cost = CASE WHEN EXCLUDED.edited_at >= tailoring_jobs.edited_at THEN EXCLUDED.cost ELSE tailoring_jobs.cost END,
    edited_at = GREATEST(tailoring_jobs.edited_at, EXCLUDED.edited_at),
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_tailoring_job', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION complete_tailoring_job(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  UPDATE tailoring_jobs SET
    return_done_at = (p_payload->>'return_done_at')::timestamptz,
    edited_at = (p_payload->>'edited_at')::timestamptz,
    sync_seq = v_seq
  WHERE id = (p_payload->>'id')::uuid AND org_id = v_org_id;

  v_result := jsonb_build_object('applied', FOUND, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'complete_tailoring_job', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION upsert_laundry_job(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO laundry_jobs (
    id, org_id, branch_id, order_line_id, physical_unit_id, customer_id,
    phase, send_date, expected_return_date, created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, current_branch_id(),
    (p_payload->>'order_line_id')::uuid, (p_payload->>'physical_unit_id')::uuid,
    (p_payload->>'customer_id')::uuid, p_payload->>'phase',
    (p_payload->>'send_date')::date, (p_payload->>'expected_return_date')::date,
    v_edited, v_edited, v_seq
  )
  ON CONFLICT (id) DO UPDATE SET
    send_date = CASE WHEN EXCLUDED.edited_at >= laundry_jobs.edited_at THEN EXCLUDED.send_date ELSE laundry_jobs.send_date END,
    expected_return_date = CASE WHEN EXCLUDED.edited_at >= laundry_jobs.edited_at THEN EXCLUDED.expected_return_date ELSE laundry_jobs.expected_return_date END,
    edited_at = GREATEST(laundry_jobs.edited_at, EXCLUDED.edited_at),
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_laundry_job', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION complete_laundry_job(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  UPDATE laundry_jobs SET
    return_done_at = (p_payload->>'return_done_at')::timestamptz,
    edited_at = (p_payload->>'edited_at')::timestamptz,
    sync_seq = v_seq
  WHERE id = (p_payload->>'id')::uuid AND org_id = v_org_id;

  v_result := jsonb_build_object('applied', FOUND, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'complete_laundry_job', v_result);
  RETURN v_result;
END;
$$;

CREATE OR REPLACE FUNCTION upsert_attachment_metadata(p_operation_id UUID, p_payload JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_org_id UUID := current_org_id();
  v_cached JSONB := check_processed_op(p_operation_id);
  v_edited TIMESTAMPTZ := (p_payload->>'edited_at')::timestamptz;
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
  IF v_cached IS NOT NULL THEN RETURN v_cached; END IF;

  v_seq := next_sync_seq(v_org_id);
  INSERT INTO attachments (
    id, org_id, branch_id, owner_type, owner_id, purpose,
    mime_type, byte_size, created_at, edited_at, sync_seq
  ) VALUES (
    (p_payload->>'id')::uuid, v_org_id, (p_payload->>'branch_id')::uuid,
    p_payload->>'owner_type', (p_payload->>'owner_id')::uuid,
    p_payload->>'purpose', p_payload->>'mime_type',
    (p_payload->>'byte_size')::bigint,
    COALESCE((p_payload->>'created_at')::timestamptz, v_edited), v_edited, v_seq
  )
  ON CONFLICT (id) DO UPDATE SET
    storage_path = COALESCE(attachments.storage_path, EXCLUDED.storage_path),
    edited_at = GREATEST(attachments.edited_at, EXCLUDED.edited_at),
    sync_seq = v_seq;

  v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  PERFORM record_processed_op(p_operation_id, v_org_id, 'upsert_attachment_metadata', v_result);
  RETURN v_result;
END;
$$;

