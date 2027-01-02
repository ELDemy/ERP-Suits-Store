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

- **Password-only sign-in + local one-way offline verifier hash *(Linux online, wrong-password, and session-persistence verified; offline live test & Android review deferred)*:**
  - Single login model: **Username + Password** (default) or **Email + Password**. Removed PIN UI (`SetPinDialog`, PIN tabs), PIN UseCases, and PIN sync.
  - **No plaintext or decryptable passwords:** Never decrypt, download, or store plaintext/reversibly encrypted cloud passwords.
  - On each **online** sign-in (which mints a fresh Supabase JWT strictly for that user's `auth.uid()`), compute and save a **device-only one-way salted slow hash** (`SecretHasher`, PBKDF2-HMAC-SHA256, 100,000 iterations, bound to `(org_id, employee_id, salt)`) of the password locally in `local_auth_pins` so that employee can sign in **offline** on that device when there is no internet (5-attempt / 30s local cooldown).
  - Online sign-in always verifies against Supabase directly (wrong online password never falls back to offline verifier) and refreshes the local verifier hash when a password changes.
  - Removed `pin_hash` and `pin_salt` from the **local Drift `employees` table** (`schemaVersion` 3 → 4 via `TableMigration`, clearing legacy 4–6 digit PIN rows in `local_auth_pins`). Kept the already-applied Supabase migration `0005` untouched for now (`DriftSyncLocalStoreImpl` safely ignores unknown server columns during `pull_changes`).
- **Username lookup (`username + password`):** Uses `employees.username` (unique per org, case-insensitive; migration `0004_employee_username.sql`, applied in Supabase) and Edge Function `supabase/functions/username-login/index.ts` (deployed with `--no-verify-jwt`) so emails are never exposed on failed lookups.
- **Staff password reset (no plaintext passwords):** Owner / authorized staff (`can_manage_employees`) reset any staff member's password via Edge Function `supabase/functions/admin-reset-staff-password/index.ts` (`auth.admin.updateUserById`). Never store plaintext or reversibly encrypted passwords.
- **Routing:** Keep the demo shell accessible when `showDemo` is true (with **Sign In** / **Account & Sync** in Settings); open `LoginScreen` directly in release builds.
- **Manual Sync scope:** **Sync Now** runs both DB sync (`SyncEngine.syncNow(...)`) and pending attachment uploads (`AttachmentSyncService.uploadPending()`).
- **Feature-scoped auth error messages:** `LoginScreen` maps `AppError` via `lib/features/auth/presentation/errors/auth_error_mapper.dart` (`toAuthMessage(l10n)`) with `authError*` AR/EN keys instead of generic cross-screen messages (including distinct copy for invalid server URL path / `PGRST125` vs unavailable `username-login` Edge Function). Each feature owns its own localized error mapper going forward.

### Superseded / removed (PIN design)

- Cross-device synced PIN (`employees.pin_hash` / `employees.pin_salt` locally, `set_employee_pin` RPC constant, `SetPinDialog`, `UnlockWithPinUseCase`, `SetPinUseCase`, PIN login tab) has been removed from the Flutter app and local DB schema (`v4`).

## Questions for the implementation discussion

Whether initial provisioning of a new device always requires one-time internet access; self-service email recovery SMTP setup for staff with personal emails.

## Example to validate with the owner

After a user switch the next employee cannot reopen the previous employee’s draft or see private cached information.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
