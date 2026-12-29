# Attachments, Photos & File Storage Guide

> **Status:** Reference & planning notes for Slice 3 (Supabase / Storage) and future capture UI — **not approved for migrations, package installation, or code changes yet.**
> Confirmed schema rules live in [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) and [OFFLINE_SYNC.md](OFFLINE_SYNC.md). Open questions are listed at the bottom.

---

## 1. Storage Architecture (Aligned with Existing Schema)

Never store image binaries inside Drift (SQLite) or PostgreSQL tables. Store **metadata in the database** and **files in private file/object storage**:

1. **Local (offline-first):** Save compressed images in **app-owned private storage** (via `path_provider`, application support directory — not the public Gallery or Downloads folder). Track them in the device-only Drift table `local_attachment_files` (`attachment_id`, `local_path`, `upload_status`, `last_error`, `updated_at`).
2. **Synced metadata:** Save the `attachments` row (`id`, `org_id`, `branch_id`, `owner_type`, `owner_id`, `purpose`, `storage_path`, `mime_type`, `byte_size`) in the same local transaction as the business write. Sync metadata **before** uploading the file.
3. **Remote (cloud):** Upload binaries in a separate retryable queue to **Backblaze B2** private buckets (**confirmed**: `five-star-ids` and `five-star-files`; accessed only through a server-side Supabase Edge Function minting short-lived presigned URLs — never put B2 keys in Flutter). Keep the local copy until upload succeeds. Keep storage access behind a narrow interface in `core/` so the backend can be swapped later if needed.

> **Current code note:** Both `Attachments` and `LocalAttachmentFiles` are already defined in [finance_and_local_tables.dart](../../lib/core/database/tables/finance_and_local_tables.dart). Neither `ownerType` nor `purpose` has a `CHECK` constraint in Drift, so adding `'employee'` or `'product_variant'` values does not require changing the Drift table definition.

### Confirmed Local Caching & Eviction Policy
- **Product photos:** Keep cached locally on each device (upload once, download once per device).
- **Customer ID photos:** Do **not** keep permanently on phones. Keep photos for **active customers for 30 days after their last action** (confirmed), then evict the local copy from the device (re-download on demand if needed later).
- **Configurable max cache size (FIFO):** Support a configurable maximum local folder size; when exceeded, delete the **oldest** cached photos first (FIFO).
- **Safety invariant:** Never auto-evict a file whose `upload_status` is not `'uploaded'` (unsent offline work must never be deleted before reaching cloud storage).
- **Low-disk-space check:** Check available device storage before caching/saving new files (show a clear localized warning or evict already-uploaded cached files first if space is low).

---

## 2. Photo Types & Security Mapping

| Photo type | `owner_type` | `purpose` (suggested) | `branch_id` | Security & access |
| --- | --- | --- | --- | --- |
| **Customer IDs** | `'customer'` | `'national_id_front'`, `'national_id_back'` | `NULL` (shared across branches) | **Sensitive PII** — private, restricted RLS, short-lived signed URLs only |
| **Employee IDs** | `'employee'` *(add to docs/policies)* | `'national_id_front'`, `'national_id_back'` | `NULL` or employee's branch | **Sensitive PII** — private, restrict to authorized roles (e.g., `can_manage_employees`), signed URLs only |
| **Invoice photos** | `'order'` | `'paper_invoice'` | Order's `branch_id` | Private, org + branch scoped, signed URLs |
| **Product photos** | `'product'` *(or `'product_variant'`)* | `'product_photo'` | `NULL` (shared catalog) | Private org bucket *(or separate cached/public bucket later if a public storefront is added)* |
| **Damage / inspection photos** | `'order_line'` / `'piece_check'` | `'damage_before'`, `'damage_after'` | Line's `branch_id` | Private, org + branch scoped, signed URLs |

**Two-bucket layout (confirmed on Backblaze B2, both private):**
- **`five-star-ids`** — customer IDs and employee IDs (front & back). Enforce stricter Edge Function permission checks, keep separate retention/backup rules, and serve via short-lived presigned URLs only.
- **`five-star-files`** — product photos, paper invoices, damage/inspection photos, tailoring/laundry photos.
- **Multi-tenancy:** Never create a bucket per customer or per organization; isolate tenants by `{org_id}/` path prefix enforced server-side.
- **Relative paths only:** Store only the relative key (e.g., `{org_id}/customers/{id}.webp`) in `attachments.storage_path`, never a hardcoded Backblaze URL, so future migrations (`rclone sync`) require zero DB row rewrites.
- **Credentials rule:** Keep B2 application keys strictly server-side (Supabase Edge Function Secrets / local untracked `supabase/.env`) — never in Flutter assets, Dart code, docs, or Git.

---

## 3. Capture, Auto-Crop & Mandatory Crop Flow

Platform capabilities differ, so hide them behind one narrow service (e.g., `DocumentCaptureService` in `core/`) so screens and Cubits stay shared across Windows and Android.

### Android — Auto-Crop (`google_mlkit_document_scanner`)
- Uses Google ML Kit Document Scanner for automatic edge detection, perspective straightening, shadow cleanup, manual corner nudging, and optional gallery import.
- No camera permission is required in `AndroidManifest.xml` (Google Play Services owns the camera UI).
- **Offline-first caveat:** The scanner module downloads **once** via Google Play Services on first use. After that, scanning and cropping run **100% offline on-device**. Devices without Google Play Services, with `< 1.7 GB` RAM, or offline *before* the first download will throw an error — catch it and fall back to the manual crop screen below.
- *(Optional improvement: check/pre-install the module while online via Android `ModuleInstallClient` during provisioning.)*

### Windows, Linux & Android Fallback — Mandatory Manual Crop (`crop_your_image`)
- ML Kit is mobile-only and does **not** support Windows or Linux.
- Use a pure-Flutter cropper widget such as `crop_your_image` (supports Windows, Linux, and Android).
- **Force cropping in the UI:** Do not expose a direct "Save raw photo" action for IDs or invoices. Every captured/picked image routes through the crop screen, and the only way forward is **Crop & Confirm** followed by a readability preview.

### Preset Aspect Ratios
- **ID cards (front/back):** Lock crop ratio to standard ISO ID-1 (`1.586:1`) to exclude desk/background waste.
- **Paper invoices:** Free-form rectangle (or portrait default) to fit tall or short receipts.
- **Product photos:** `1:1` or `4:5` for consistent catalog grid cards.

### Unified Pipeline
1. **Android (when Play Services scanner is ready):** Launch ML Kit scanner → returns already cropped and straightened image.
2. **Windows / Linux / Android fallback:** Pick or capture image → mandatory crop step with preset aspect ratio.
3. **Preview & confirm:** Staff verifies ID numbers or invoice totals are sharp and legible before saving.
4. **Resize & compress** (off the UI thread; never re-compress an already saved file).
5. **Persist:** Write compressed file to app-owned storage and insert `attachments` + `local_attachment_files` rows in one Drift transaction.

---

## 4. Compression Guidelines (Preserve Readability)

Most file bloat comes from **oversized phone camera dimensions** (12–48 MP, 3–6 MB), not from encoding detail. **Crop first, resize second, keep reasonable quality** — never crush quality to 20–30% and never force a fixed tiny KB cap.

| Photo type | Max long edge | Quality | Format | Color | Typical size |
| --- | --- | --- | --- | --- | --- |
| **Customer & employee IDs** | 1600 px | 80–85% | JPEG / WebP | Keep **color** *(preserves face & ID details)* | ~250–450 KB |
| **Paper invoices** | 1600–1800 px | 75–82% | JPEG / WebP | Color or high-contrast scan | ~150–350 KB |
| **Product photos** | 1080–1280 px | 78–82% | WebP / JPEG | Keep **color** | ~120–250 KB |
| **Product grid thumbnail** *(optional)* | 350–400 px | 75% | WebP / JPEG | Keep **color** | ~20–40 KB |

---

## 5. Supabase Plan Limits & Sizing Reference

*(Snapshot checked December 2026 — verify current pricing on supabase.com before going live.)*

| Limit | Free | Pro (\$25/month) |
| --- | --- | --- |
| **Postgres database** | 500 MB *(plenty for years of ERP text data)* | 8 GB |
| **File storage** | **1 GB** *(50 MB max/file)* | **100 GB** *(\$0.0213/GB overage)* |
| **Egress (bandwidth)** | 5 GB + 5 GB cached / month | 250 GB + 250 GB cached / month |
| **Automatic DB backups** | **None** | Daily (7-day retention) |
| **Inactivity pause** | **Pauses after 7 days** of inactivity | Never pauses |

> **Backup warning:** On **both** Free and Pro, Supabase automatic backups cover PostgreSQL data and Auth configuration **only** — they do **not** include files stored in Storage buckets. Plan separate backup/redundancy for uploaded objects if required.

### 1 GB Free Storage Estimate
- **Uncompressed (3–6 MB/photo):** ~170–330 photos *(exhausted in weeks)*.
- **Compressed (~200–250 KB avg):** ~4,000–5,000 photos *(e.g., ~500 product photos ≈ 100 MB, ~40 employee IDs ≈ 10 MB, leaving ~890 MB for ~3,500–4,000 customer ID & invoice photos — roughly 1–2 years at 5–10 photos/day, or 2–3 months at 50+ photos/day)*.
- **Higher-detail IDs (~350–400 KB avg):** ~2,500–2,800 photos in 1 GB (~250,000+ in 100 GB Pro).

### Recommended Upgrade Path & External Storage Options
1. **Dev, demos & Five Star pilot:** Supabase Free (1 GB) works with compression and local caching, or start on **Backblaze B2 / Cloudflare R2** (both 10 GB free).
2. **Live production:** Move Supabase to **Pro (\$25/mo)** for daily automatic DB backups and no inactivity pauses.
3. **External object storage comparison (decided before Slice 3):**
   - **Supabase Storage:** 100 GB included on Pro (\$0.0213/GB overage). Simplest developer setup — uses Supabase Auth + RLS directly with no Edge Function or extra credentials.
   - **Backblaze B2:** 10 GB free (no credit card), **\$6.95/TB/mo** (~\$0.00695/GB), free egress up to **3× stored data** (\$0.01/GB after, or free via partner CDNs). **99.999999999% (11 nines) annual durability** (Vault Reed-Solomon erasure coding), **99.9% monthly uptime SLA**, **EU Central (Amsterdam)** region option (lowest latency for Egypt/MENA), SOC 2 Type II. Requires one small Supabase Edge Function to mint short-lived presigned S3 upload/download URLs (never store B2 keys in Flutter).
   - **Cloudflare R2:** 10 GB free, **\$0.015/GB/mo** (moving to **\$0.0185/GB/mo** Jan 2027 for new accounts), **\$0 egress always**. Same Edge Function presigned-URL pattern.
   - **Cloudinary:** Poor fit for private cached ERP archives — 25 free credits/month pooled across storage/bandwidth/transformations, then a steep jump to **\$89–\$99/month** (Plus, 225 credits).
   - **End-user UX impact (B2 vs. Supabase Storage):** Virtually identical for staff because uploads run in the background queue and cached files open instantly from disk; the only difference is ~100–300 ms on a cold fetch/upload to request a presigned URL.

---

## 6. Open Decisions to Confirm Before Slice 3

- [x] **Cloud storage provider:** Backblaze B2 (confirmed — buckets created).
- [x] **Bucket layout:** Two private buckets (`five-star-ids` and `five-star-files`) — confirmed.
- [x] **ID visibility permissions:** Employee IDs restricted to `can_manage_employees`; customer IDs restricted to `can_view_customer_ids` (confirmed and applied in `0002_rls_and_storage.sql` and `PermissionKey`).
- [ ] **Product photo granularity:** Attach photos to `product` (shared across colors/sizes) or `product_variant` (per color/size)?
- [ ] **Cloud retention policy:** Keep customer/employee ID photos indefinitely in cloud storage, or archive/delete customer IDs after rental closure + X days?
- [ ] **Employee ID local cache & max folder size default:** Confirm local retention for employee IDs (likely never cached on regular staff phones) and default value for the max local cache folder size (e.g., 500 MB; customer ID TTL is confirmed at **30 days**).
- [ ] **Storage backup strategy:** Confirm how Storage bucket files will be backed up independently of Postgres DB backups.
- [ ] **Package approval:** Approve exact packages (`google_mlkit_document_scanner`, `crop_your_image`, image picker/compression, `file_selector`) before adding dependencies.
