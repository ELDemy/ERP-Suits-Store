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

Preserve the theme palette and sidebar styling. Keep the demo flag visible. Use selectable display text and try the lightly elevated page surface described in the [design system](../design/DESIGN_SYSTEM.md). [Settings](SYS-03-settings.md) is the entry point for the existing language control.

## Questions for the implementation discussion

The first [Phase 1 review](../plans/phase-1-foundation.md) uses fictional data in a Windows shell with sidebar, top bar and Home. Home uses a [product grid](HOME-01-product-grid.md) with a dedicated details screen. Use the sidebar for destinations including المواعيد and كاشير. Group related screens in a horizontal tab bar within their parent destination. Place تقويم الحجوزات inside المواعيد and keep the five groups stacked in its daily view. The component playground follows in Phase 2.

Which controls belong in the first playground review? What minimum widths, compact and spacious row heights and keyboard bindings should we test?

## Example to validate with the owner

Resize a selected booking to a narrow layout, adjust density and enlarge text. Selection and unsaved values survive without clipping.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Design system](../design/DESIGN_SYSTEM.md)
