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

## Questions for the implementation discussion

What should trigger retries? Who resolves conflicts? What should happen if access changes before upload or one photo fails?

## Example to validate with the owner

A lost server response followed by retry does not duplicate a payment. Two incompatible rentals leave evidence of both attempts with only one server-confirmed allocation.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Sync and recovery](../architecture/OFFLINE_SYNC.md)
