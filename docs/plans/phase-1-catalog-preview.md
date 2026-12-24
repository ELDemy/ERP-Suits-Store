# HOME-01 · Catalog for the client proposal

**State** — Implemented under [agent rule 2](../../AGENTS.md), awaiting Windows review. [Home](../features/HOME-01-product-grid.md) owns the browser. [Shared responsibilities](../features/OVERLAPS.md) also cover the [picker](../features/INV-04-selection-and-scanning.md).

The preview uses quick category chips alongside إيجار for the Windows client proposal. The code badge over the photo and gold sale price replace the earlier title and code layout.

## Windows layout

- Keep the existing sidebar, trial content surface, preview flag and search with one filter icon. Place the result count next to the heading to keep the grid high on the screen. Allow the picker's actions to wrap.
- Use the existing localized category labels followed by إيجار. Active chips replace their icon with a check and use gold accents. The controls and reset action wrap to fit.
- Preserve the photo-first cards, code badge, gold sale price and secondary rental price. Check consistent photo crops, long names, keyboard focus, hover, and text selection. Allow two title lines when necessary. Keep card taps and Cashier selections distinct from copying a code.
- The owner requested six or eight additional products. Six were added for twelve total, filling rows of 2, 3, 4 or 6 cards. The new square JPEGs are AI-generated demo illustrations matched to the original studio backgrounds. Prices, identifiers, sizes and colors are fictional. The owner captures the Arabic view at the proposal window size.

## Shared behavior and files

1. In `lib/features/catalog/presentation/catalog_browser.dart`, derive the chips directly from the applied categories. Reuse `CatalogFilters` in `catalog_filter_dialog.dart` for immutable category edits and size matching. Keep dialog draft edits isolated. Both entry points use the same controls with independent query and filters.
2. Category changes take effect immediately. Multiple choices broaden the category match. Clearing the last category includes all categories. Intersect with search, sizes and the independent rental-price condition. Use the existing dialog badge for applied category and size choices. Reset inside the dialog edits its draft. The browser reset clears all filters and search. Keep an accessible way to recover from zero matches.
3. Keep [Cashier](../features/POS-01-checkout.md) responsible for confirmed selection. Check the existing picker and Home callers without changing checkout. Use existing localization labels and design tokens. Scope is local to the fictional preview. Exclude inventory writes, real availability, new packages and global styling changes.

## Verification

Dart static analysis passed for `lib` and `test`. The demo has 12 distinct codes and 12 readable, square JPEGs. The catalog contains four suits, three shirts, two pairs of shoes and three accessories. Owner runtime checks follow.

- In Home select suits and shirts. Expect seven results. Toggle rental and expect four suits. Turn rental off and apply size 42 in the dialog to see the white shirt. Verify cancel, reset, empty results and clearing the last chip. Confirm chips reflect edits from the dialog.
- In Cashier hide a selected product with a chip, then confirm it still reaches the cart. Check that Home keeps its own filters. Verify code copying, keyboard activation, Arabic and English, resizing and enlarged labels.
- Update focused cases in `test/widget_test.dart`. The same chip text may appear inside the dialog and behind it. Scope dialog interactions to the dialog. Check source formatting, Dart analysis and diffs.
- Owner runs tests and reviews Windows first. Check the full screenshot for clipped rows, excessive scrolling, truncated names, layout shifts and RTL placement. Android adaptation follows that review, with owner checks for wrapping and touch targets.
