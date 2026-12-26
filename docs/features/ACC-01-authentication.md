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

## Confirmed decisions (December 2026)

- **Offline PIN decoupled from cloud password:** First sign-in on a device authenticates with the cloud account (storing the Supabase `refresh_token` in OS secure storage) and configures a local PIN stored **only as a salted slow hash** bound to the employee and device.
- Daily app unlock checks only the local PIN hash so the app stays usable offline regardless of cloud token lifetime. Never download password hashes or store plaintext cloud passwords on client devices.
- When online, the SDK refreshes the session silently in the background. If the refresh token is invalid/revoked/expired, the employee can still open and use the app offline, while the sync indicator shows a localized error asking to sign in again to resume syncing.

## Questions for the implementation discussion

Which sign-in identifier and recovery channel are used? Does initial provisioning of a new device require one-time internet access? How are failed PIN attempts locked out on a shared PC?

## Example to validate with the owner

After a user switch the next employee cannot reopen the previous employee’s draft or see private cached information.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
