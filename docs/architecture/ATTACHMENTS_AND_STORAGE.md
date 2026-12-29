# Attachments, Photos & File Storage Guide

> **Status:** Reference & planning notes for Slice 3 (Supabase / Storage) and future capture UI — **not approved for migrations, package installation, or code changes yet.**
> Confirmed schema rules live in [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) and [OFFLINE_SYNC.md](OFFLINE_SYNC.md). Open questions are listed at the bottom.

---

## 1. Storage Architecture (Aligned with Existing Schema)

Never store image binaries inside Drift (SQLite) or PostgreSQL tables. Store **metadata in the database** and **files in private file/object storage**:

1. **Local (offline-first):** Save compressed images in **app-owned private storage** (via `path_provider`, application support directory — not the public Gallery or Downloads folder). Track them in the device-only Drift table `local_attachment_files` (`attachment_id`, `local_path`, `upload_status`, `last_error`, `updated_at`).
2. **Synced metadata:** Save the `attachments` row (`id`, `org_id`, `branch_id`, `owner_type`, `owner_id`, `purpose`, `storage_path`, `mime_type`, `byte_size`) in the same local transaction as the business write. Sync metadata **before** uploading the file.
3. **Remote (cloud):** Upload binaries in a separate retryable queue to **Supabase Storage** (private bucket). Keep the local copy until upload succeeds. Keep storage access behind a narrow interface in `core/` so the backend can be swapped later if needed.

> **Current code note:** Both `Attachments` and `LocalAttachmentFiles` are already defined in [finance_and_local_tables.dart](../../lib/core/database/tables/finance_and_local_tables.dart). Neither `ownerType` nor `purpose` has a `CHECK` constraint in Drift, so adding `'employee'` or `'product_variant'` values does not require changing the Drift table definition.

---

## 2. Photo Types & Security Mapping

| Photo type | `owner_type` | `purpose` (suggested) | `branch_id` | Security & access |
| --- | --- | --- | --- | --- |
| **Customer IDs** | `'customer'` | `'national_id_front'`, `'national_id_back'` | `NULL` (shared across branches) | **Sensitive PII** — private, restricted RLS, short-lived signed URLs only |
| **Employee IDs** | `'employee'` *(add to docs/policies)* | `'national_id_front'`, `'national_id_back'` | `NULL` or employee's branch | **Sensitive PII** — private, restrict to authorized roles (e.g., `can_manage_employees`), signed URLs only |
| **Invoice photos** | `'order'` | `'paper_invoice'` | Order's `branch_id` | Private, org + branch scoped, signed URLs |
| **Product photos** | `'product'` *(or `'product_variant'`)* | `'product_photo'` | `NULL` (shared catalog) | Private org bucket *(or separate cached/public bucket later if a public storefront is added)* |
| **Damage / inspection photos** | `'order_line'` / `'piece_check'` | `'damage_before'`, `'damage_after'` | Line's `branch_id` | Private, org + branch scoped, signed URLs |

**Separating sensitive ID photos:**
- Never place customer or employee ID photos in a public bucket or serve them via permanent public URLs.
- Either put them in a **separate private bucket** (e.g., `sensitive-ids`) or enforce stricter path-prefix RLS policies (e.g., `{org_id}/ids/{owner_type}/{id}.{ext}`) so standard catalog/invoice access cannot read ID documents.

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

### Recommended Upgrade Path
1. **Dev, demos & Five Star pilot:** Free plan works with mandatory compression and local caching (avoids re-downloading product photos and reduces egress).
2. **Live production:** Move to **Pro (\$25/mo)** primarily for daily automatic DB backups, no inactivity pauses, and 100 GB storage (covers multiple customer orgs sharing one project).
3. **Future large scale (> 100 GB or heavy egress):** Swap the storage adapter behind `core/` to **Cloudflare R2** (S3-compatible, zero egress fees) or **Backblaze B2** without changing the `attachments` table design.

---

## 6. Open Decisions to Confirm Before Slice 3

- [ ] **ID visibility permissions:** Who can view employee IDs (e.g., owner/HR via `can_manage_employees`) vs. customer IDs (any branch staff vs. restricted role)?
- [ ] **Product photo granularity:** Attach photos to `product` (shared across colors/sizes) or `product_variant` (per color/size)?
- [ ] **Bucket layout:** Separate `sensitive-ids` bucket vs. strict path-prefix RLS inside a single org bucket?
- [ ] **Retention policy:** Keep customer/employee ID photos indefinitely, or archive/delete customer IDs after rental closure + X days?
- [ ] **Local device cleanup:** After upload succeeds, purge sensitive ID copies from the device (re-download on demand when online) or keep them cached locally for offline viewing?
- [ ] **Storage backup strategy:** Confirm how Storage bucket files will be backed up independently of Postgres DB backups.
- [ ] **Package approval:** Approve exact packages (`google_mlkit_document_scanner`, `crop_your_image`, image picker/compression, `file_selector`) before adding dependencies.
