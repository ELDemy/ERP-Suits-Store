# UX-02 · Interface

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Employees can use the same controls predictably on a resizable Windows PC and a touch device.

## Scope from the feature matrix

Configurable branding, light theme, collapsible desktop sidebar with a top tab bar for related screens, mobile bottom navigation and more menu, reusable controls, component playground, keyboard and touch access, resizable windows, saved display density.

## Employee workflow

Review typography, controls and master-detail layouts in the playground. Compare Compact, Comfortable and Spacious. Start with a 56-pixel standard row and 11-pixel panels. Test keyboard, touch and large text.

## Responsibility and overlap

Own shared theme tokens, density effects, navigation shell and reusable presentation. [SYS-01 Organizations](SYS-01-organizations.md) supplies brand values. [SYS-03 Settings](SYS-03-settings.md) saves choices. [DAY-01 Appointments](DAY-01-today.md) owns appointment-specific actions.

Other briefs referencing this feature include [SYS-01 Organizations](SYS-01-organizations.md), [UX-01 Languages](UX-01-languages.md), [SYS-03 Settings](SYS-03-settings.md).

## Phase 1 review decisions

Use the approved gold selection treatment for the sidebar and compact bar. Keep the demo flag in the wide header. In compact windows keep the configured compact logo on the left in a raised rounded frame and right-align one heading. Home shows the branch name alone. Other screens use the page title. Nested pages place Back beside the title at the right edge. Keep these positions in Arabic and English. Apply the [motion and loading guidance](../design/DESIGN_SYSTEM.md#motion-and-loading). Use selectable display text and try the lightly elevated page surface described in the [design system](../design/DESIGN_SYSTEM.md). [Settings](SYS-03-settings.md) is the entry point for the existing language control.

**Compact page controls** — Home uses its inline search field. Center the appointment date and its calendar icon between the day arrows above the list. Cashier opens product selection from a labeled button above the cart. Keep picker confirmation beside the selection count. More opens its list directly.

## Questions for the implementation discussion

**Approved navigation.** Both layouts share الرئيسية, المواعيد, كاشير and المزيد. For Phase 4, add dedicated sidebar entries (**Option A**) for **العملاء** (Customers) and **المخزون** (Inventory / Catalog management) alongside the compact navigation / المزيد grouping. More lists the available secondary screens, starting with الإعدادات. Details and pickers stay inside their parent workflows. The selected destination has a full gold background with a dark Lucide icon and bold label. See the [navigation and readability plan](../plans/phase-1-navigation-readability.md).

The first [Phase 1 review](../plans/phase-1-foundation.md) uses fictional data in a Windows shell with sidebar, top bar and Home. Home uses a [product grid](HOME-01-product-grid.md) with a dedicated details screen. Use the sidebar for destinations including المواعيد and كاشير. Group related screens in a horizontal tab bar within their parent destination. Open the appointment calendar from the date above the five daily groups. The component playground follows in Phase 2.

Which controls belong in the first playground review? What minimum widths, compact and spacious row heights and keyboard bindings should we test?

## Deferred enhancements (to revisit)

- **Desktop notification toast / popup (replace plain bottom `SnackBar` on wide/Windows layouts):** Requested for later review following desktop best practices (e.g., top-end or top-center non-blocking toast, icon + semantic tone, explicit dismiss button, pause-on-hover, auto-dismiss timer, stacking limit, keyboard/screen-reader announcement, reduced motion, and RTL/LTR-aware placement). Exact placement and styling are still open to confirm before implementation; compact/Android layouts may keep bottom `SnackBar` or a compact toast.

## Example to validate with the owner

Resize a selected booking to a narrow layout, adjust density and enlarge text. Selection and unsaved values survive without clipping.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Design system](../design/DESIGN_SYSTEM.md)
