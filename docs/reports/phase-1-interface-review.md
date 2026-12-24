# UX-02 · Phase 1 interface review

**Status** — Ready for owner verification on Windows. Android adaptation follows the Windows review. [Approved plan](../plans/phase-1-interface-review.md) · [Current task](../planning/CURRENT_TASK.md)

## Changes

- The shell keeps the fictional-data badge and opens Settings from navigation. The existing language Cubit switches the session between Arabic and English. Every fresh launch starts in Arabic.
- A shared white content panel uses the existing 11-pixel radius, a light shadow and margins of 12 pixels on desktop and 8 in compact windows. Display text supports selection.
- Home and the Cashier picker share product cards and a category and size filter dialog. Each browser keeps its own choices. The picker retains selected items when filters hide them.
- The daily appointments view uses neutral surfaces and independent expansion state for five groups and four subsections. The booking calendar reads the selected day's bookings independently.

## Static evidence

The Dart analyzer reported no issues for `dart analyze lib test`. The formatter reported zero changes across the 15 edited Dart sources and test files. The Arabic and English resources were regenerated. Regression coverage in [widget_test.dart](../../test/widget_test.dart) includes session language, selection gestures, filters, picker state and appointment expansion.

## Owner review

The owner runs `flutter test test/widget_test.dart` and `flutter run -d windows`. Project tests, app startup and visual checks await owner verification. The [foundation report](phase-1-foundation.md) records the earlier Windows startup issue.

| Check | What to verify on Windows |
| --- | --- |
| AC1 | Filter Home, open details, change to English in Settings and return. Check navigation, query, filters and preview badge. Restart and check Arabic. |
| AC2 | Drag across a product code or appointment reference and copy it. Check the clipboard and confirm the screen and selection stay put. Click a card and activate one with the keyboard. |
| AC3 | Use the [catalog example](../features/HOME-01-product-grid.md) in both browsers. Check the count, Cancel, Escape, outside dismissal, Reset and Apply. Hide a selected Cashier item with a filter and confirm it still reaches the cart. |
| AC4 | Resize the window with enlarged text in both languages. Review the raised panel, card title and code placement, hover, focus and pressed feedback. |
| AC5 | On December 23 in the preview, collapse إرسال in المغسلة and استلام in الخياط. Close and reopen a parent, switch tabs, dates and languages, and check the saved choices, counts, neutral rows and calendar results. |

Record Windows feedback in the [current task](../planning/CURRENT_TASK.md). Android review will cover touch selection, compact navigation, the keyboard and system back.
