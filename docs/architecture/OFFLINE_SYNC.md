# Offline operation and synchronization

## Product behavior

An already provisioned device can show saved data, create a customer, enter a sale or rental, confirm a reservation, collect a cash payment, update preparation, complete stages and capture invoice photos while offline. Show cached report freshness. An offline success means saved on this device. It does not guarantee server confirmation or visibility elsewhere.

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

1. Bind the operation to the signed-in employee, organization, branch and stable operation ID. Validate known stock, permissions and required fields locally.
2. Persist business changes and a durable pending operation in one local transaction. Preserve photo files in app-owned storage with retryable references. Show local success only after the relevant writes succeed.
3. Observe local Drift queries. Resume pending work after restart and retry when online. Respect dependencies such as customer before booking and booking before receipt.
4. Validate permissions and business constraints on the server. Deduplicate retries using the operation ID. Use transactional checks for inventory allocation, reservation overlap and financial entries.
5. Record acknowledgement locally. If another device changed availability, retain the local work and show a resolution task. Never silently discard a payment, overwrite a confirmed reservation or auto-charge twice.
6. Pull authorized changes and refresh local projections. Keep queues separate across accounts. Expose unsent entries during sign-out and recovery. A server backup cannot contain entries that never reached it.

## Failure cases to demonstrate

- Restart between a local save and an upload.
- Lose a response after the server accepts a payment, then retry.
- Lose connectivity mid-photo upload and resume without losing the attachment.
- Two offline employees commit the same piece. Preserve evidence, surface a conflict, prevent a second confirmed server allocation and require authorized resolution.
- Revoke access before queued work reaches the server. Quarantine denied work without leaking it to the next employee.
- Suppress the advisory, change employee, restore the advisory and verify the visible offline status.

Agree session expiry, sync triggers, numbering, conflict resolution authority, reference data freshness, backup retention and attachment lifecycle before implementation.
