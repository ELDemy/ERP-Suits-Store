# UX-02 Navigation and readability

**Approved by the owner after selecting a gold background for the full active tab.** [Windows review pending](../reports/phase-1-navigation-readability.md). [Interface brief](../features/UX-02-interface.md) · [Shared responsibilities](../features/OVERLAPS.md)

The owner requested the visual polish and chose الرئيسية, المواعيد, كاشير and المزيد for the compact bar. More lists available secondary destinations. Settings is the only entry today. This replaces the fourth direct compact Settings shortcut from the [interface review](phase-1-interface-review.md).

## Approved scope

| Area | Change and ownership | Risk and check |
| --- | --- | --- |
| UX-02 in `lib/app/navigation/app_destinations.dart`, `shell/app_shell.dart`, `router/app_router.dart` and a More screen | Use the same four destinations in the sidebar and floating bar. Reuse the existing router branches and keep `/settings` reachable within More. Use Lucide house, calendar, cart and grid on both platforms. | Keep More selected in Settings. Back returns to More. Preserve Home search, details, appointment state and the Cashier draft during resize and tab changes. |
| UX-01 in `lib/l10n/app_ar.arb` and `app_en.arb` | Add المزيد and More, regenerate localizations. SYS-03 keeps the session language selector. | Check both directions, focus, accessible labels and the preview flag. |
| UX-02 in `lib/shared/design_system/app_theme.dart` and `lib/app/app.dart` | Trial fixed logical sizes 28, 20 and 16 for page, section and body text with system scaling. Preserve the owner's 1920 × 1080 reference. Keep 11 for panels and buttons, rounded filter chips, light card outlines and distinct control outlines. | Compare Arabic at 1280 × 720 and 1920 × 1080. Check large text, keyboard focus and disabled states. Review existing theme edits before merging. |
| HOME-01 and INV-04 in `catalog_browser.dart` | Share the search border and chip styles. Use dark gold for focus and selected outlines, a check for selection and champagne on dark navigation. Review product name, size and both prices. Keep the narrow single-column fallback. | Check Home and the Cashier picker for clipping, code copying and selection retention. |

Use the current packages and in-memory state. Scope excludes new business screens, permission changes, data changes and checkout changes. Roll back individual presentation changes while preserving existing owner edits.

## Review sequence

1. Prepare focused regressions in `test/widget_test.dart` for navigation, language, Back and resize. Implement shared styles and Windows sidebar first. Check formatting, static analysis and diffs. Owner runs widget tests and reviews Windows with mouse, keyboard, RTL and LTR.
2. Review the shared compact layout by narrowing the Windows window below 720 logical pixels. The black floating bar starts at 68 high with 16 side margins. The whole selected item uses a gold background, dark icon and bold label in both layouts. Check visible labels, safe areas, reduced motion, keyboard entry and bottom clearance. Apply any Android adjustments after Windows review.
3. Owner checks narrow Windows and Android at 320 and 380 logical pixels, enlarged text, gesture area, keyboard, last product reachability and Back. Record both reviews before completion.
