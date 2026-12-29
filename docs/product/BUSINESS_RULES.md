# Business rules and policy questions

These constraints apply across features. A proposed implementation detail remains subject to the feature discussion.

## Agreed constraints

- Keep one organization's users, local records, files, identifiers, reports and queued writes isolated from other organizations. Each employee belongs to **one organization only** (no multi-org employees). When adding an employee, the admin assigns a branch and an employee type (role) whose permissions apply automatically. Check branch access and action permissions independently.
- Treat product, variant and individual physical unit as distinct concepts. **Every physical unit (sale, rental and accessories)** gets its own unique barcode-format code (checked for uniqueness per organization during entry; indexed without dropping offline-synced duplicates). Staff can scan, enter manually, or use auto-generated codes formatted `{CAT}-{VARIANT}-{BRANCH}{DEVICE}-{SEQ}` with **unpadded** branch number and org-wide `device_num` concatenated directly without a separator (e.g., branch `1` + device `2` → `12`, branch `11` + device `10` → `1110`). Barcodes are completely separate from invoice numbers (`{BB}{DDD}{SSSSSS}`). If an ultra-rare ambiguous concatenation ever collides on sync, keep both records and flag a duplicate-barcode conflict for staff review. The catalog displays one card per variant showing the available quantity; selecting it displays the available unit codes to pick from. Products are **sellable by default** and carry an `is_rentable` flag (with rental price when enabled) so rentable pieces can be either rented or sold; products are archived instead of hard-deleted.
- Bookings and sales are separate with separate invoices and **no mixed lines** (each order is strictly one immutable type: `'sale'`, `'rental'`, or `'service'` for walk-in customer tailoring/laundry). A rental booking/invoice cannot be converted into a sale invoice — if a customer buys an item, create a new sale invoice.
- Offline digital invoice numbers use a **compact fixed-width numeric string** `{BB}{DDD}{SSSSSS}` (2-digit branch + **3-digit** org-wide device number + 6-digit per-device sequence, e.g. `01002000142`), stored as text to preserve leading zeroes (`UNIQUE (org_id, invoice_number)`). A remote `devices` table assigns a new sequential **org-wide** `device_num` (independent of branch) on each initial online provisioning so any device can sign in to any authorized account/branch without collisions (reinstalls get a new number).
- Interbranch inventory transfers are **not needed** (excluded from scope).
- No hard-deleting business records or physical units: use explicit statuses (`available`, `sold`, `retired`, `lost`, `damaged_out_of_service`) plus `archived_at` soft-archive so `sync_seq` propagates removals and historical records stay intact.
- Partial rental returns and damage deductions are supported: at return, staff confirm the state of each piece, optionally add notes, and record the amount collected from the customer (which may be **more than or less than** the security deposit).
- **Handover payment & deposit gate:** A suit cannot be handed over until the **full price is paid** (**whole order paid before any suit leaves** on multi-suit orders) and the **security deposit is collected** for that line. An employee may change the deposit to `0` and hand over without one.
- **Actors & GUIDs:** Every record stores the employee who **performed** the operation (not the session that uploaded it). Employee IDs are device-generated GUIDs whether created online or offline.
- **Dependency-scoped sync failures:** A failed sync operation holds back **only the operations that depend on it** (replacing "stop the whole batch"). Concurrent edits resolve strictly by **last edit wins (`edited_at`)** without changed-field merging. Use **one single `last_pulled_seq` cursor** (no per-branch cursors for now; optimize later if needed) and save it at the end of the sync process. Non-owner devices pull customers and the current branch's data only; owner devices pull all branches.
- Each suit is **one physical unit with one barcode** plus a piece checklist (e.g., jacket, pants, vest) checked at handover and return so missing or damaged sub-pieces are flagged without multiplying barcodes.
- Assign the **exact physical piece at booking or purchase time** (not deferred).
- Track order stages and dates at the **line level** (each item moves independently). Sale orders support the same optional steps as rentals except the customer return date and post-return washing. Rental conflict blocking (`blocked_to`) runs through the **return-from-wash date** (default: return date + 2 days — day +1 wash send, day +2 return from wash). **Same-day rental turnaround is disabled** (inclusive `<=` overlap check between `blocked_from` and `blocked_to`).
- Reject a known overlap locally while entering a booking. If two offline devices book the same physical piece for overlapping dates — or sell the exact same barcoded unit (or rent and sell it concurrently) — **keep both orders and flag a conflict** for staff review (no "last one wins" and no server DB constraint blocking/rejecting completed transactions).
- The whole app must work fully offline (online is an advantage, not a requirement), including editing roles and prices.
- A cashier can be allowed to give discounts, refund, and cancel orders; the owner controls this access.
- Tailoring and washing have no supplier accounts.
- Preserve scheduled appointments and actual completion separately. A fitting, preparation status, item location, settlement and reservation status can change independently.
- Keep receipt, advance against price and refundable security deposit distinguishable. Use exact amounts and record payment method, employee and branch. A correction preserves the original entry, actor, time and reason. No destructive financial deletion.
- Keep original paper invoice references separate from new digital invoice numbering. Preserve historical prices on existing transactions.
- Respect promotional consent and provide individual review before WhatsApp sharing. A reminder or message draft does not authorize automatic sending.
- Preserve digits `0123456789`, leading zeroes and readable mixed-direction identifiers. Display branch-local business dates consistently. Store all money amounts as **integer minor units (piasters, `EGP × 100`)** with no tax/VAT calculation in v1. **Display EGP amounts as whole pounds by default** (no piastres — not used in everyday Egyptian pricing); display piastres/decimals **only when a discount produces a fractional pound amount**.

## Questions to resolve with the owner

| Before working on | Ask about |
| --- | --- |
| Organizations and access | Hosting model, cross-branch visibility, shared PCs, first login, offline session expiry, revocation and account switching with unsent work |
| Customers and imports | Duplicate customers, shared phone numbers, required fields, photo retention, legacy flags, missing dates and balances |
| Scheduling | Opening hours, date-only sorting, time zone, same-day turnaround, late returns, rescheduling and cancellation |
| Stock | Negative stock, bundles |
| Handover | Required checklist, outstanding balance on closure |
| Finance | Rounding, reversals, allocation, shift cutoff, discrepancies, offline closing and reconciliation |
| Synchronization | Who resolves exceptions, failed files, recovery after device loss and audit of manual resolutions |
| Reporting and operation | Profit and commission formulas, due-date alerts, reporting period, recovery objectives, backup frequency and export formats |

Only raise questions relevant to the current task. Record the owner's answers in the feature brief. Update this document where a decision affects multiple features.
