# Supabase Migrations (Slice 3)

SQL schema, Row Level Security (RLS), Storage policies, and transactional sync RPCs for Five Star ERP.

## Migration order

1. `migrations/0001_core_schema.sql` — 22 synced tables (composite tenant FKs, hard `UNIQUE (org_id, barcode)` and `UNIQUE (org_id, invoice_number)`, no DB overlap constraints) + server-only `org_sync_counters` and `processed_operations`.
2. `migrations/0002_rls_and_storage.sql` — `current_org_id()`, `current_branch_id()`, `has_permission(key)`, RLS read policies (direct client writes revoked), and `erp-attachments` Storage bucket org-prefix policies.
3. `migrations/0003_sync_rpcs.sql` — `next_sync_seq`, `register_device` (`device_num` `00..99`), `pull_changes` (`FOR SHARE`), `detect_unit_conflicts`, and idempotent RPCs matching `lib/core/sync/sync_constants.dart` (`SyncRpcNames`).

## Key confirmed rules

- **Auto-barcode format:** `{CAT}-{VARIANT}{DD}{SSSSS}` (e.g., `SUIT-NV520200001`; 2-digit zero-padded org-wide `device_num` + 5-digit zero-padded sequence). Enforced with hard `UNIQUE (org_id, barcode)` on PostgreSQL.
- **Invoice number format:** `{BB}{DDD}{SSSSSS}` (`UNIQUE (org_id, invoice_number)`).
- **Offline conflicts:** Concurrent bookings/double-sales keep both orders and record canonical pairs (`order_line_a_id < order_line_b_id`) in `unit_conflicts`.
- **No direct client writes:** All mutations go through `SECURITY DEFINER` RPCs using `processed_operations` for idempotency.

## Notes before Slice 4 (live sync client)

- Align `create_order` payload in `order_mapper.dart` to include the `lines` JSON array when wiring `RemoteDataSource` (Supabase client).
- Review and run against a local/staging Supabase project before production (`supabase db reset` / `supabase db push`).

