# SYN-01 · Offline work

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee can keep working during a connection outage and see what is saved locally.

## Scope from the feature matrix

The whole app must work fully offline (online is an advantage, not a requirement). Cached records and reports, local entry of customers, bookings, rental confirmations, sales, cash payments, stage changes, checklists, attachments, and offline editing of roles and prices. Persistent offline state and suppressible warning.

## Confirmed decisions (December 2026)

- Full offline authority: the entire app works offline, including editing roles and prices.
- Open for discussion: whether initial provisioning of a brand-new device requires one-time internet access, and how offline actions by later-disabled accounts are handled (deferred).

## Employee workflow

Show cached data and freshness, warn before offline commitments, allow the user to suppress the advisory and save approved changes and photos durably. Show unsent work after restart.

## Responsibility and overlap

Own local durability and offline feedback. [RNT-01 Availability](RNT-01-availability.md) and [INV-02 Stock](INV-02-stock.md) enforce known availability constraints. [SYS-03 Settings](SYS-03-settings.md) restores the warning. [SYN-02 Synchronization](SYN-02-synchronization.md) delivers queued work. Domain owners still validate each action.

Other briefs referencing this feature include [ACC-01 Authentication](ACC-01-authentication.md), [SYS-03 Settings](SYS-03-settings.md), [SYN-02 Synchronization](SYN-02-synchronization.md).

## Questions for the implementation discussion

Which actions need a current session or online authority? How long may devices stay offline? What if storage is full or a user signs out with unsent work?

## Example to validate with the owner

Confirm an offline rental and restart before reconnecting. The booking and photo remain visible locally. Dismissing the advisory does not hide sync status or known conflicts.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Sync and recovery](../architecture/OFFLINE_SYNC.md)
