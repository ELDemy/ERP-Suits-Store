# OPS-03 · Backup and handover

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

The customer can recover business data and understand how to operate the delivered system.

## Scope from the feature matrix

Scheduled database backups, separate file backups, export, tested restoration, schema guide, recovery instructions, deployment, customer-controlled access to records and handover.

## Employee workflow

Agree backup frequency and retention, copy database and uploaded files separately, export records, test a restore and provide schema and recovery guides with deployment and handover checks.

## Responsibility and overlap

Own operational recovery and handover. [MIG-01 AppSheet](MIG-01-appsheet.md) owns import reconciliation. [SYN-02 Synchronization](SYN-02-synchronization.md) reports unsent changes that cannot yet be in a server backup. [REP-02 Reports](REP-02-reports.md) covers business reports rather than recovery copies.

Other briefs referencing this feature include [SYN-02 Synchronization](SYN-02-synchronization.md), [MIG-01 AppSheet](MIG-01-appsheet.md).

## Questions for the implementation discussion

Who controls each account and backup location? How much data loss and downtime are acceptable? Which restore evidence must the owner see?

## Example to validate with the owner

Restore a safe backup to an isolated environment. Verify totals and sample attachments, and disclose any unsynced device entries outside the backup.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Sync and recovery](../architecture/OFFLINE_SYNC.md)
