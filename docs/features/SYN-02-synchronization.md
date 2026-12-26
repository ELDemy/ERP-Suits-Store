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
- **Overlapping offline bookings:** Keep both bookings and flag a conflict (no "last one wins" for bookings; no server constraint blocking overlapping rentals).
- **Versioning vs conflict resolution:** Store both device timestamps (`edited_at` / `created_at` / `deleted_at`, to resolve master-data conflicts by latest edit time) and a **monotonic org-wide sync counter (`sync_seq`)** backed by a locked counter row inside the saving transaction (not a Postgres `SEQUENCE`) to pull new or updated remote rows reliably.
- **Ordered upload:** Upload outbox entries in order and cancel/stop the sync batch on failure, showing a clear localized error message explaining the exact problem.

## Questions for the implementation discussion

What should trigger retries? How should actions from a disabled account or removed permission be handled on sync (deferred)? What happens if one photo fails?

## Example to validate with the owner

A lost server response followed by retry does not duplicate a payment. Two offline devices booking the same piece for overlapping dates keep both bookings on the server and both are flagged as a conflict for staff resolution.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Sync and recovery](../architecture/OFFLINE_SYNC.md)
