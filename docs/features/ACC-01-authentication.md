# ACC-01 · Authentication

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee can sign in on a shared computer and end the session without exposing the previous employee’s data.

## Scope from the feature matrix

Individual sign-in, sign-out, password recovery, session handling and active employee context.

## Employee workflow

Establish the employee session, recover access if needed, restore an eligible session on restart and clear the previous user’s visible state on sign-out.

## Responsibility and overlap

Own identity and session lifecycle. [ACC-02 Employees and permissions](ACC-02-employees-and-permissions.md) determines privileges. [SYN-01 Offline work](SYN-01-offline-work.md) handles available offline work. [SYN-02 Synchronization](SYN-02-synchronization.md) retains outstanding operations under their original actor.

Other briefs referencing this feature include [ACC-02 Employees and permissions](ACC-02-employees-and-permissions.md).

## Questions for the implementation discussion

Which sign-in identifier and recovery channel are used? How long may an existing session operate offline?

## Example to validate with the owner

After a user switch the next employee cannot reopen the previous employee’s draft or see private cached information.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
