# Phase 1 · Interface review

**State** — Approved and implemented for [Windows review](../reports/phase-1-interface-review.md). The owner confirmed multi-select categories and sizes and independent send and receive subsections before approving this [Phase 1](phase-1-foundation.md) revision.

## Outcome and ownership

The primary feature is [UX-02](../features/UX-02-interface.md). The owner wants a quieter schedule, more room for catalog search, a clearer distinction between product name and code, and copyable information. The [overlap guide](../features/OVERLAPS.md) identifies the consumers.

| Area and files | Owner and change | Integration check |
| --- | --- | --- |
| `lib/app/shell/app_shell.dart`, `navigation/app_destinations.dart`, `router/app_router.dart`, new `lib/features/settings/presentation/settings_screen.dart` | SYS-03 presents language options. UX-02 owns navigation. UX-01 uses the existing LocaleCubit. Activate the existing Settings label in the sidebar and provide compact access. Keep the preview flag. | Switch language in Settings. Return to the same product detail or picker draft, then restart in Arabic. |
| `lib/shared/design_system/page_content.dart` and `app_theme.dart` | UX-02 supplies a lightly raised surface and selectable display text. Review Home, picker, details, daily schedule, calendar, Cashier and Settings. | Drag to copy a code and verify a single click still opens details or selects an item as appropriate. |
| `lib/features/catalog/presentation/catalog_browser.dart` and a local dialog widget as needed | HOME-01 and INV-04 share presentation. Each browser owns its applied filters. POS-01 retains its picker selection. | A cashier can filter, select, change filters and keep selected products. Home keeps its own state. |
| `lib/features/appointments/presentation/appointments_screen.dart` | DAY-01 handles the five stacked groups. Make group headers keyboard and touch accessible and remove yellow casts from appointment surfaces. | Collapse one group, resize and change language. Other groups, calendar counts and scheduled work remain accurate. |
| `lib/l10n/app_ar.arb`, `lib/l10n/app_en.arb`, `test/widget_test.dart` | UX-01 supplies new labels and semantics. Update the old direct English button test to visit Settings. | Check both directions, Western digits and enlarged text. |

## Confirmed interaction choices

- Both Home and the Cashier picker support multiple selected categories and multiple selected sizes in the filter dialog.
- All five daily groups collapse independently. Each إرسال and استلام subsection within المغسلة and الخياط also collapses independently. Use each parent and direction together to distinguish the four controls in both languages.

## Approved interaction choices

- Use Settings as the fourth preview destination, with Arabic and English choices. Keep the existing Arabic and English preview badge wording. Use the current session lifetime and startup behavior.
- Use Flutter selection regions for display text. Exclude action labels and navigation controls from selection so keyboard commands, text entry, row toggles and card taps stay reliable. Verify drag-to-copy and mobile long press on interactive cards.
- Try one white panel around the scrollable content of each page below the global bar. Start with a 12-pixel outer margin on desktop, 8 on compact layouts, 11-pixel corners, a shadow offset of 2 and blur of 6. Avoid stacking heavy shadows on inner cards.
- Keep search visible. Show a filter icon with the number of selected options. Group chips by category and size. Match any chosen value within a group and require a match in each populated group as well as the search query. An empty group allows every value. Apply commits draft choices together. Cancel, Escape and outside dismissal discard the draft. Reset clears just the draft filters. Preserve the typed query. Each browser owns its own filter state.
- Use the darker gold theme color for titles. Align the product name and LTR code to opposite logical edges. Stack the code below the title when the card width, text scale or label length requires it. Use hover elevation, a visible keyboard focus ring and pressed feedback. Keep the existing Home details and picker selection actions.
- Start expanded. Keep expansion state in memory across dates, locale changes and resizing. Reopening a parent restores each child’s previous state. The [updated date control](../features/DAY-01-today.md) opens the calendar and returns to the selected daily list.

## Limits and sequence

The proposal covers presentation and session-only state for the existing fictional preview. Retain other screens' routes and data ownership. Scope excludes stored preferences, density controls, inventory writes, stage changes, new filter fields, backend work, permission changes and package upgrades. Keep the existing Cubit lifetimes. Dialog drafts and group expansion are local UI state.

1. After approval, inspect the existing working tree again. Edit localized resources and shared presentation first. Review generated localization output when available. Keep changes isolated so the trial surface can be adjusted independently.
2. Prepare focused regression checks. Implement the Windows shell and Settings first, then both catalog entry points and the daily schedule. The owner reviews Windows with keyboard, mouse, large text, resizing and both languages.
3. Adapt the same flows for Android after Windows review. The owner checks touch selection, system back, dialog dismissal, keyboard visibility and compact layout.
4. Agent checks include formatting changed Dart sources, static analysis, links and diff review. The owner runs project tests and platform checks. Keep review status visible in the handoff.

## Acceptance examples for review

- **AC1** — Switch to English from Settings and return to filtered Home. The query and filters survive. The preview flag stays visible in both directions.
- **AC2** — Copy a product code or appointment reference without opening a card, changing a selection or collapsing a section. Verify keyboard and touch activation separately.
- **AC3** — In Home and the Cashier picker, select suits and shirts plus sizes 52 and 42. Verify the [catalog example](../features/HOME-01-product-grid.md), Apply, Cancel, Reset and empty results. Each browser retains its own filters and the picker keeps selected items.
- **AC4** — Resize a product card with a long title. The code moves below it when space runs out. Neither text overlaps or clips.
- **AC5** — Collapse إرسال in المغسلة. Its استلام and both subsections of الخياط stay visible. Collapse استلام in الخياط, then close and reopen المغسلة. Confirm that both independent choices survive, with the correct records and counts. Review neutral rows and panel margins in RTL and LTR.

## Review checkpoint

Record static evidence and hand off the Windows review to the owner before Android adaptation.
