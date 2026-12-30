-- Five Star ERP — Migration 0004: Employee Username
-- Adds optional per-organization unique username for staff quick login
-- (username + password via Edge Function `username-login`, and offline
-- username + PIN via local `local_auth_pins`).

ALTER TABLE employees
  ADD COLUMN IF NOT EXISTS username TEXT;

CREATE UNIQUE INDEX IF NOT EXISTS idx_employees_org_username
  ON employees (org_id, lower(username))
  WHERE username IS NOT NULL;

