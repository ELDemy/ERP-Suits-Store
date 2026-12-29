# Offline operation and synchronization

## Product behavior

The whole app must work fully offline. Being online is an advantage, not a requirement. An already provisioned device can show saved data, create a customer, enter a sale or rental, confirm a reservation, collect a cash payment, update preparation, complete stages, edit roles and prices, and capture invoice photos while offline. Show cached report freshness. An offline success means saved on this device. It does not guarantee server confirmation or visibility elsewhere.

When changing a sale or rental commitment offline, check known local conflicts first. If none is known, allow the employee to proceed after an advisory warning unless previously dismissed.

> **الجهاز غير متصل بالإنترنت**
>
> قد تكون بيانات المخزون غير محدثة. تأكد من زملائك أن القطعة لم تُبع أو تُؤجَّر لعميل آخر قبل إتمام العملية. ستُحفظ العملية على هذا الجهاز وتتم مزامنتها عند عودة الاتصال.
>
> ☐ عدم إظهار هذا التنبيه مرة أخرى
>
> متابعة العملية · إلغاء

Scope suppression by device, organization and employee. Restore it from settings. Keep the connection indicator visible regardless. Never suppress a known conflict, permission error or failed transaction. Show last successful sync, pending operations and photos, failures, retry and manual sync.

## Proposed engineering approach for review

1. Bind the operation to the **acting employee** (who performed the action, not whichever session happens to upload it), organization, branch and stable operation ID. Employee IDs are client-generated UUIDs/GUIDs whether created online or offline. Validate known stock, permissions and required fields locally.
2. Persist business changes and a durable pending operation in one local transaction. Compress captured photos into app-owned storage with an `attachments` metadata row; sync DB records first, then upload files in a separate retryable queue to Supabase Storage (keeping local copies until upload succeeds). Show local success only after the relevant local writes succeed.
3. Observe local Drift queries. Resume pending work after restart and retry when online. Respect dependencies such as customer before booking and booking before receipt.
4. Execute each sync action/batch through a **PostgreSQL RPC function (`supabase.rpc(...)`)** so server work runs in a single ACID transaction (all-or-nothing rollback on error). Validate permissions and business constraints on the server, deduplicate retries using the operation ID, and return structured error codes for localized messages.
5. Record acknowledgement locally. If two devices booked the same rental piece for overlapping dates while offline (or double-sold / rent-vs-sale collided on the same unit) — **keep both records and flag a conflict** for staff review (no "last one wins" and no server database constraint blocking overlapping rentals). Auto-barcodes use fixed-width `{CAT}-{VARIANT}{DD}{SSSSS}` (`UNIQUE (org_id, barcode)` on PostgreSQL) so distinct devices cannot collide. Never silently discard a payment or auto-charge twice.
6. Pull authorized changes using a **monotonic org-wide sync counter (`sync_seq`)** backed by a single locked counter row inside the saving transaction (not a Postgres `SEQUENCE`, so numbers become visible in commit order) and save the pull cursor **at the end** of the sync process. Non-owner devices pull customers and the current branch's data only; owner devices pull all branches. For concurrent edits to a record, **last edit wins by `edited_at`** (no changed-field merging). If an outbox operation fails, hold back **only the operations that depend on it** (replacing "stop the whole batch") and show a clear localized error explaining what went wrong. Keep queues separate across accounts. Expose unsent entries during sign-out and recovery. A server backup cannot contain entries that never reached it.
7. Separate local offline unlock from cloud authentication: store a salted slow hash of the employee's local PIN (bound to employee + device) for daily offline unlock, and keep the Supabase `refresh_token` in OS secure storage for silent background token refresh when online. Never download password hashes or store plaintext cloud passwords on devices. If the refresh token is revoked or expired, keep the app usable offline and display a localized error on the sync indicator asking the user to sign in again to sync.

## Failure cases to demonstrate

- Restart between a local save and an upload.
- Lose a response after the server accepts a payment, then retry.
- Lose connectivity mid-photo upload and resume without losing the attachment.
- Two offline employees book the same piece for overlapping dates. Keep both bookings, preserve evidence, flag a conflict on both bookings and in appointments, and require staff resolution (change piece/dates, or cancel and refund).
- An outbox entry fails validation or hits an error. Hold back only the operations that depend on it and show a clear localized error identifying the problem without discarding the local record.
- Suppress the advisory, change employee, restore the advisory and verify the visible offline status.

Agree device provisioning exception, disabled-account actions (deferred), sync retry triggers, numbering, reference data freshness, backup retention and attachment lifecycle (see [attachments and storage guide](ATTACHMENTS_AND_STORAGE.md#6-open-decisions-to-confirm-before-slice-3)) before implementation.
