# Supabase Migrations (Slice 3)

SQL schema, Row Level Security (RLS), Storage policies, and transactional sync RPCs for Five Star ERP.

## Migration order

1. `migrations/0001_core_schema.sql` — 22 synced tables (composite tenant FKs, hard `UNIQUE (org_id, barcode)` and `UNIQUE (org_id, invoice_number)`, no DB overlap constraints) + server-only `org_sync_counters` and `processed_operations`.
2. `migrations/0002_rls_and_storage.sql` — `current_org_id()`, `current_branch_id()`, `has_permission(key)`, and RLS read policies (direct client writes revoked). `attachments_read` restricts employee IDs to `can_manage_employees` and customer IDs to `can_view_customer_ids`. Binary files live in **Backblaze B2** (`five-star-ids` and `five-star-files`), **not** a Supabase Storage bucket.
3. `migrations/0003_sync_rpcs.sql` — `next_sync_seq`, `register_device` (`device_num` `00..99`), `pull_changes` (`FOR SHARE`), `detect_unit_conflicts`, and idempotent RPCs matching `lib/core/sync/sync_constants.dart` (`SyncRpcNames`).
4. `migrations/0004_employee_username.sql` — optional per-org unique `employees.username`.
5. `migrations/0005_synced_employee_pins.sql` — `employees.pin_hash`/`pin_salt` and `set_employee_pin` RPC.
6. `migrations/0006_grant_authenticated_select.sql` — explicit `GRANT SELECT` to `authenticated` on the 22 synced tables (keeping `anon` and direct writes revoked, and server-only tables locked down).

## Key confirmed rules

- **Auto-barcode format:** `{CAT}-{VARIANT}{DD}{SSSSS}` (e.g., `SUIT-NV520200001`; 2-digit zero-padded org-wide `device_num` + 5-digit zero-padded sequence). Enforced with hard `UNIQUE (org_id, barcode)` on PostgreSQL.
- **Invoice number format:** `{BB}{DDD}{SSSSSS}` (`UNIQUE (org_id, invoice_number)`).
- **Offline conflicts:** Concurrent bookings/double-sales keep both orders and record canonical pairs (`order_line_a_id < order_line_b_id`) in `unit_conflicts`.
- **No direct client writes:** All mutations go through `SECURITY DEFINER` RPCs using `processed_operations` for idempotency.

## Notes before Slice 4 (live sync client)

- Align `create_order` payload in `order_mapper.dart` to include the `lines` JSON array when wiring `RemoteDataSource` (Supabase client).
- Add a Supabase Edge Function to mint short-lived **Backblaze B2** presigned upload/download URLs for `five-star-ids` and `five-star-files`, storing rotated scoped B2 credentials in Supabase Secrets (`supabase secrets set ...`).
- Review and run against a local/staging Supabase project before production (`supabase db reset` / `supabase db push`).

