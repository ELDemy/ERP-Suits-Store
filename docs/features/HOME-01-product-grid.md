# HOME-01 · Product grid

**Discussion draft.** Home, search and filters are confirmed. Discuss the remaining interactions before approving an [implementation plan](../templates/PLAN.md).

## Scope from the feature matrix

The landing page displays a searchable, filterable product grid. Keep browsing separate from inventory administration and checkout.

## Employee workflow

Open الرئيسية at launch. Search for a product and narrow the results using filters. Open a matching card on its dedicated product details screen. Keep the search specific to products, independent of any future global search.

## Phase 1 review decisions

Keep search and a single filter button for category and size. Show the code on the photo, the product name beneath it, the sale price in dark gold and the optional rental price below.

Category and size each allow multiple selections. The same dialog serves Home and the Cashier picker. Each screen keeps its own filter choices.

Match any selected category and any selected size. An empty field accepts every value. Apply commits both sets together. Cancel discards edits, and Reset clears the draft choices while keeping the search query. Keep the restrained lift on pointer hover, visible focus border and pressed feedback from the [interface review](../plans/phase-1-interface-review.md).

## Proposal preview · category chips

Keep search in the page toolbar. The compact Home header shows the logo and the localized branch name (الفرع الرئيسي). Use the product title on wide Home and retain the picker title in Cashier.

**Owner decision** — Home keeps rental and category chips on one horizontally scrollable line in Arabic and English. Animate visible result changes when filters apply or clear. Preserve query, size choices and selection.

**Approved** — Use the same one-row layout in the Cashier picker. Keep the last chip and reset action reachable with touch, mouse and keyboard.

**Confirmed** — Keep the إيجار chip. Add visible category chips for بدل, قمصان, أحذية and إكسسوارات in the same style. The Windows catalog will appear in the client proposal. The owner likes the current photo-led browser with the code on the photo and the sale price in dark gold.

**Preview implementation** — Home and Cashier use the same quick controls. Category chips update immediately and use the dialog's applied categories. Clearing the last category includes all categories. إيجار independently requires a rental price. Keep search and size choices when toggling chips. The [catalog preview](../plans/phase-1-catalog-preview.md) uses twelve fictional items including the new brown suit, two shirts, brown Oxfords and two belts under accessories.

## Responsibility and overlap

Home owns grid presentation and current search and filter selections. Reuse inventory search with [INV-04](INV-04-selection-and-scanning.md). Read product information from [INV-01](INV-01-catalog.md), branch quantities from [INV-02](INV-02-stock.md) and physical pieces from [INV-03](INV-03-rental-assets.md). Only [RNT-01](RNT-01-availability.md) can determine availability for a requested rental interval. Browsing never writes a sale, reservation or stock adjustment.

Home and product details are for browsing. [POS-01 Cashier](POS-01-checkout.md) opens a separate search and selection screen when adding products. [DAY-01](DAY-01-today.md) is the appointments destination.

## Phase 4 decisions (January 2027)

- **Drift-backed screens:** Home and product details will load from local Drift (with starter seeded products) instead of the hardcoded `demoCatalog` fixture.

## Questions for the implementation discussion

- Each card represents a variant with its derived available unit count (confirmed in [INV-01](INV-01-catalog.md)).
- Which fields belong on the card and dedicated details screen?
- Which additional filters beyond search, category, size, and rental belong in the production catalog?
- Should filters and scroll position survive navigation?

## Example to validate with the owner

Search for `FS-`, select suits and shirts, then select sizes 52 and 42. The result includes the size 52 tuxedo and the size 42 white shirt. Deselect size 42 to keep only the tuxedo. Clear the sizes to see all matching suits and shirts. Keep the query throughout.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Phase 1 draft](../plans/phase-1-foundation.md)
