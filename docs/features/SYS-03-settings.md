# SYS-03 · Settings

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Employees can change their own preferences while managers control authorized store settings.

## Scope from the feature matrix

Personal preferences, restore hidden warnings, organization and branch configuration, permission-aware settings.

## Employee workflow

Open settings in the current context. Change language or density, or restore an offline warning. Display business and branch options only where allowed. Reapply saved choices on restart.

## Responsibility and overlap

Own the settings UI and preference persistence. [UX-01 Languages](UX-01-languages.md) and [UX-02 Interface](UX-02-interface.md) apply language and density. [SYN-01 Offline work](SYN-01-offline-work.md) displays the warning. [SYS-01 Organizations](SYS-01-organizations.md) and [SYS-02 Branches](SYS-02-branches.md) own business and branch records.

Other briefs referencing this feature include [UX-01 Languages](UX-01-languages.md), [UX-02 Interface](UX-02-interface.md), [SYN-01 Offline work](SYN-01-offline-work.md).

## Phase 1 review decision

In the sidebar and compact bar, open المزيد then الإعدادات to change the session language. Settings is the first available entry in More. Reuse the app-scoped locale state and keep the preview flag in the shell. The first settings page contains Arabic and English choices. See the [navigation plan](../plans/phase-1-navigation-readability.md) and [original review plan](../plans/phase-1-interface-review.md).

## Questions for the implementation discussion

Phase 1 starts in Arabic on every fresh launch. Do not save language selection in that phase. Revisit preference lifetime when adding accounts.

Which preferences follow an employee across devices? Which organization defaults can a branch override?

## Example to validate with the owner

Restore a dismissed warning for one employee and organization on the current device. Other employees’ choices stay unchanged.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Design system](../design/DESIGN_SYSTEM.md)
