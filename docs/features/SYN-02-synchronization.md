# SYN-02 · Synchronization

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee can tell whether a local change reached the server and recover from failures.

## Scope from the feature matrix

Automatic retry, manual sync, last successful sync, queued records and photos, failures, duplicate detection, conflict reporting and recovery after restart.

## Employee workflow

Resume queued work after restart, retry safely, upload related photos, expose last success and outstanding items, and show conflicts needing review. Support manual retry.

## Responsibility and overlap

Own transfer, deduplication, acknowledgements and visible exceptions. [SYN-01 Offline work](SYN-01-offline-work.md) saves local work. [RNT-01 Availability](RNT-01-availability.md) and [PAY-01 Payments](PAY-01-payments.md) decide valid business effects. [OPS-03 Backup and handover](OPS-03-backup-and-handover.md) covers backed-up server records only.

Other briefs referencing this feature include [ACC-01 Authentication](ACC-01-authentication.md), [RNT-01 Availability](RNT-01-availability.md), [SYN-01 Offline work](SYN-01-offline-work.md), [OPS-03 Backup and handover](OPS-03-backup-and-handover.md).

## Confirmed decisions (December 2026)

- **Transactional server sync:** Apply sync actions/batches through PostgreSQL RPC functions (`supabase.rpc(...)`) so server writes run inside a single ACID transaction (all-or-nothing rollback on error).
- **Overlapping offline bookings, double sales, and duplicate barcodes:** Keep both records and flag a conflict for staff review (no "last one wins" for orders, no server constraint rejecting overlapping rentals or double-sold units including rent-vs-sale collisions on the same rentable unit, and no silent drop or hard failure if an ultra-rare offline barcode collision occurs under `{CAT}-{VARIANT}-{BRANCH}{DEVICE}-{SEQ}`).
- **Versioning vs conflict resolution:** Store both device timestamps (`edited_at` / `created_at` / `deleted_at`) and a **monotonic org-wide sync counter (`sync_seq`)** backed by a locked counter row inside the saving transaction (not a Postgres `SEQUENCE`). Concurrent edits resolve strictly by **last edit wins using client device `edited_at`** (no server time cap, no changed-field detection). Save the last synced `sync_seq` cursor **at the end** of the sync process.
- **Scoped pull:** Non-owner devices pull customers and the current branch's data only (shared reference rules still being finalized). Devices logged in as owner pull all branches. Use **one single `last_pulled_seq` cursor** (no per-branch cursors for now; reset to `0` if scope widens, optimize later if needed).
- **Dependency-scoped failure holding:** A failed outbox operation holds back **only the operations that depend on it** (replaces "stop the whole batch") and shows a clear localized error explaining the exact problem.
- **Acting employee attribution:** Every record stores the employee who **performed** the operation (not whichever session uploaded it). Employee IDs are device-generated GUIDs whether created online or offline.
- **Attachments / photos queue:** Compress photos on capture, save them in app-owned local storage with an `attachments` metadata row, sync DB records **first**, and upload binary files in a **separate retryable queue** to Supabase Storage (retaining local copies until upload succeeds, with optional cache trimming later).
- **Conflict resolution permission:** controlled by `can_resolve_conflicts` (default: Owner & Branch Manager). Cashiers see the conflict warning and can add notes; authorized staff close it with `resolved_by`, `resolved_at`, and `resolution_note`.

## Questions for the implementation discussion

What should trigger retries? How should actions from a disabled account or removed permission be handled on sync (deferred)?

## Example to validate with the owner

A lost server response followed by retry does not duplicate a payment. Two offline devices booking the same piece for overlapping dates keep both bookings on the server and both are flagged as a conflict for staff resolution.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Sync and recovery](../architecture/OFFLINE_SYNC.md)
