-- Five Star ERP — Migration 0005: Cross-device synced employee PIN hashes
-- Stores ONLY salted slow PBKDF2-HMAC-SHA256 hashes (never plaintext PINs),
-- bound to (org_id, employee_id, pin_salt), so an employee's PIN works across
-- all authenticated org devices including offline unlock.
--
-- Note: `pull_changes` already returns full `to_jsonb(e)` rows for `employees`,
-- so `pin_hash` and `pin_salt` sync down automatically once these columns exist.

ALTER TABLE employees
  ADD COLUMN IF NOT EXISTS pin_hash TEXT,
  ADD COLUMN IF NOT EXISTS pin_salt TEXT;

CREATE OR REPLACE FUNCTION set_employee_pin(
  p_operation_id UUID,
  p_payload JSONB
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_prev JSONB;
  v_org_id UUID := current_org_id();
  v_actor_id UUID := current_employee_id();
  v_target_id UUID;
  v_pin_hash TEXT;
  v_pin_salt TEXT;
  v_edited_at TIMESTAMPTZ;
  v_device_id UUID;
  v_existing employees%ROWTYPE;
  v_seq BIGINT;
  v_result JSONB;
BEGIN
  IF v_org_id IS NULL OR v_actor_id IS NULL THEN
    RAISE EXCEPTION 'unauthorized';
  END IF;

  v_prev := check_processed_op(p_operation_id);
  IF v_prev IS NOT NULL THEN
    RETURN v_prev;
  END IF;

  v_target_id := NULLIF(p_payload->>'employee_id', '')::UUID;
  v_pin_hash := NULLIF(btrim(p_payload->>'pin_hash'), '');
  v_pin_salt := NULLIF(btrim(p_payload->>'pin_salt'), '');
  v_edited_at := COALESCE(NULLIF(p_payload->>'edited_at', '')::TIMESTAMPTZ, now());
  v_device_id := NULLIF(p_payload->>'device_id', '')::UUID;

  IF v_target_id IS NULL THEN
    RAISE EXCEPTION 'employee_id_required';
  END IF;

  IF v_target_id <> v_actor_id AND NOT has_permission('can_manage_employees') THEN
    RAISE EXCEPTION 'forbidden';
  END IF;

  -- Allow clearing a PIN by passing both NULL, or setting a valid PBKDF2 hash + salt.
  IF (v_pin_hash IS NULL) <> (v_pin_salt IS NULL) THEN
    RAISE EXCEPTION 'invalid_pin_payload';
  END IF;
  IF v_pin_hash IS NOT NULL AND v_pin_hash NOT LIKE 'pbkdf2_sha256$%' THEN
    RAISE EXCEPTION 'invalid_pin_hash_format';
  END IF;

  SELECT * INTO v_existing
  FROM employees
  WHERE org_id = v_org_id
    AND id = v_target_id
    AND archived_at IS NULL
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'employee_not_found';
  END IF;

  v_seq := next_sync_seq(v_org_id);

  -- Last-write-wins using client device edited_at; rejected older edits still
  -- bump sync_seq so the losing device pulls the winner back.
  IF v_edited_at >= v_existing.edited_at THEN
    UPDATE employees
    SET pin_hash = v_pin_hash,
        pin_salt = v_pin_salt,
        edited_at = v_edited_at,
        updated_by = v_actor_id,
        device_id = COALESCE(v_device_id, device_id),
        sync_seq = v_seq
    WHERE org_id = v_org_id
      AND id = v_target_id;
    v_result := jsonb_build_object('applied', true, 'sync_seq', v_seq);
  ELSE
    UPDATE employees
    SET sync_seq = v_seq
    WHERE org_id = v_org_id
      AND id = v_target_id;
    v_result := jsonb_build_object('applied', false, 'sync_seq', v_seq);
  END IF;

  PERFORM record_processed_op(p_operation_id, v_org_id, 'set_employee_pin', v_result);
  RETURN v_result;
END;
$$;

