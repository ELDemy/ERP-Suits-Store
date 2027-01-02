# INV-03 · Rental assets

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

A manager can trace the life of one physical rental item.

## Scope from the feature matrix

Unique code, location, holder, condition, due date, next availability, cleaning, alterations, rental count, history and revenue per piece.

## Employee workflow

Open the piece by unique code. Show variant, branch, holder, condition, due date, cleaning and alteration history, next availability, rental count and earnings.

## Responsibility and overlap

Own piece identity and the consolidated record. [RNT-01 Availability](RNT-01-availability.md) supplies availability, [RNT-03 Handover and return](RNT-03-handover-and-return.md) supplies custody, [OPS-01 Laundry](OPS-01-laundry.md) and [OPS-02 Tailoring](OPS-02-tailoring.md) supply service history. [REP-02 Reports](REP-02-reports.md) defines earnings aggregation.

Other briefs referencing this feature include [RNT-01 Availability](RNT-01-availability.md), [RNT-03 Handover and return](RNT-03-handover-and-return.md), [OPS-01 Laundry](OPS-01-laundry.md), [INV-01 Catalog](INV-01-catalog.md), [INV-02 Stock](INV-02-stock.md), [INV-04 Selection and scanning](INV-04-selection-and-scanning.md), [REP-02 Reports](REP-02-reports.md).

## Confirmed decisions (December 2026)

- Both rental and sale units (including accessories) share the unique barcode-format unit coding model (manual entry, scan, or auto-generate), while rental-specific history, condition, cleaning, and revenue per piece stay tracked on rental pieces.
- Products are **sellable by default** and optionally marked `is_rentable` with a rental price. A **rental booking/invoice cannot be converted to a sale invoice** — buying an item requires creating a new sale invoice.
- **No hard deletes:** business records and physical units use explicit status (`available`, `sold`, `retired`, `lost`, `damaged_out_of_service`) plus `archived_at` soft-archive so `sync_seq` always propagates removals and past history stays intact.
- **Product details unit list & other branches (January 2027):** show **only `available` units** for the active branch by default (hide `sold`, `retired`, `lost`, `damaged_out_of_service`), flag currently handed-over rental units as **Rented**, and provide a **Check other branches** button available to **all authenticated org staff** via read-only `SECURITY DEFINER` RPC `get_other_branch_unit_counts(p_variant_id UUID)` (`0009_other_branch_unit_counts.sql`, returning only `(branch_id, branch_name, available_count)` — no barcodes, orders, cash, or customer data). Falls back to local Drift for staff with `can_view_all_branches` when offline.

## Questions for the implementation discussion

How are codes assigned, lost pieces retired and bundled revenue allocated?

## Example to validate with the owner

Two identical suits have different histories. Returning one changes its holder without changing the other.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
