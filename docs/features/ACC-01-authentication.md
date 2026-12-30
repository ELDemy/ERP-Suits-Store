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

- **Dual sign-in options:** Support both **email + password** (cloud auth via Supabase) and **username + password or PIN** (username/PIN for quick staff switching and offline unlock).
- **Username lookup (`username + password`):** Uses `employees.username` (unique per org, case-insensitive; migration `0004_employee_username.sql`, applied in Supabase) and Edge Function `supabase/functions/username-login/index.ts` (deployed with `--no-verify-jwt`) so emails are never exposed on failed lookups.
- **Cross-device synced PIN hashing & policy:** Pure Dart `crypto` PBKDF2-HMAC-SHA256 (100,000 iterations, 16-byte CSPRNG salt) bound to `(org_id, employee_id, pin_salt)` (NOT `device_id`). Stored in `employees.pin_hash` / `employees.pin_salt` (migration `0005_synced_employee_pins.sql`) and updated via idempotent RPC `set_employee_pin` (self or `can_manage_employees`), plus cached locally in `local_auth_pins` for immediate offline unlock before the next pull. 4–6 numeric digits; 5 failed attempts trigger a 30-second local cooldown.
- **Staff password & PIN reset (no plaintext passwords):** Owner / authorized staff (`can_manage_employees`) reset any staff member's password (and optionally clear their synced PIN) via Edge Function `supabase/functions/admin-reset-staff-password/index.ts` (`auth.admin.updateUserById`). Never store plaintext or reversibly encrypted passwords.
- **Token refresh on PIN unlock:** Unlocking with PIN also attempts a silent Supabase `refreshSession()`. If online and valid, the session stays fresh; if offline, unlock still succeeds; if expired/revoked, unlock still succeeds offline and flags `needsCloudReauth` in the UI.
- **Routing:** Keep the demo shell accessible when `showDemo` is true (with **Sign In** / **Account & Sync** in Settings); open `LoginScreen` directly in release builds.
- **Manual Sync scope:** **Sync Now** runs both DB sync (`SyncEngine.syncNow(...)`) and pending attachment uploads (`AttachmentSyncService.uploadPending()`).
- **Offline PIN decoupled from cloud password:** Never download cloud password hashes or store plaintext cloud passwords on client devices. Daily app unlock checks only the salted slow PIN hash (`employees.pin_hash`/`pin_salt` or local `local_auth_pins` fallback) so the app stays usable offline regardless of cloud token lifetime.
- When online, the SDK refreshes the session silently in the background. If the refresh token is invalid/revoked/expired, the employee can still open and use the app offline, while the sync indicator shows a localized error asking to sign in again to resume syncing.

## Questions for the implementation discussion

Whether initial provisioning of a new device always requires one-time internet access; self-service email recovery SMTP setup for staff with personal emails.

## Example to validate with the owner

After a user switch the next employee cannot reopen the previous employee’s draft or see private cached information.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
