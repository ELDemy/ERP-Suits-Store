# Current task

**Active phase · Phase 2 · Design system (planning complete, awaiting implementation plan approval)** — Lean Phase 2 scope is confirmed in [DESIGN_SYSTEM.md](../design/DESIGN_SYSTEM.md) and [COMPONENT_CATALOG.md](../design/COMPONENT_CATALOG.md):
- Typed `BrandConfig` feeding `AppTheme` (Five Star default + sample second brand toggle in playground only)
- Local per-device display density (`Compact 44 / Comfortable 56 / Spacious 68` logical px; scoped per employee on that device in Phase 3)
- Core controls: `AppButton`, `AppIconButton`, `AppTextField`, `AppPhoneField` (leading zeroes intact), `AppMoneyField` (integer piasters), `AppQuantityField`, `AppConfirmDialog`, `AppBottomSheet` / `AppSidePanel`, status badges, and empty / error / retry views
- Baseline keyboard behavior (Tab/Shift+Tab, gold focus ring, Escape on overlays, Enter on safe forms)
- Separate dev-only `/playground` route guarded by `kDebugMode` with a link inside Settings (hidden in release builds)
- Breakpoints: keep `720` logical px for sidebar-to-floating-bar switch; `<600` / `600–839` / `840–1199` / `>=1200` for content/grid columns

Deferred from Phase 2: `AppDataTable`, attachment capture/preview, offline banner/sync UI, and global desktop hotkeys. Next step is presenting and approving the Phase 2 implementation plan in chat before editing code or adding dependencies.

---

## Previous handoff · Phase 1 (awaiting owner verification)

**Approved in chat · Windows review pending** — The shared [compact header](../features/UX-02-interface.md), [appointment date selection](../features/DAY-01-today.md), [scrolling chips](../features/HOME-01-product-grid.md) and [motion and loading](../design/DESIGN_SYSTEM.md#motion-and-loading) are implemented. The compact preview label stays hidden. Static analysis passed. The owner runs `flutter test test/widget_test.dart` and reviews Windows first.

**Review checks** — Resize through 720 down to 320 and 380 logical pixels. In both languages check the raised compact logo on the left, the branch name alone on Home, page title and nested Back on the right, inline Home search, centered appointment date controls and the Cashier button above the cart. Verify large text, drafts and the wide sidebar banner after resize. Drag to the last chip in Home and Cashier, apply and clear filters, then test rapid changes with reduced motion. Tap the appointment date, cancel, choose a populated and an empty day, move to each date limit and check collapsed groups. Verify real loading with the delayed widget fixture. Ready demo records display immediately. Android touch, keyboard, Back, rotation and safe areas follow owner confirmation on Windows.

**Catalog outline review** — Check the restored light outlines on idle search, chips and the filter button in Home and the Cashier picker. Compare with keyboard focus and selected filters.

**Windows review pending** — [Navigation and readability](../plans/phase-1-navigation-readability.md) is ready for [owner checks](../reports/phase-1-navigation-readability.md). Check the gold selection in the sidebar and a narrow Windows window. Open المزيد → الإعدادات, switch language, use Back and check search and Cashier selections after resize. Review Android after Windows.

**Catalog preview** — The [Windows catalog](../plans/phase-1-catalog-preview.md) has twelve fictional products and quick multi-select category chips alongside إيجار in Home and Cashier. Owner verification is pending. Review the Arabic grid at the proposal window size, chip and dialog selections, code copying and Cashier selection retention.

**Checkpoint** — The [approved interface review](../plans/phase-1-interface-review.md) is implemented for Windows review. The [handoff](../reports/phase-1-interface-review.md) covers static checks and the owner's runtime checks.

**Owner review** — Check language switching in Settings, the wide preview flag, panel margins, text selection and product card interactions. Try multiple categories and sizes in both Home and the Cashier picker. Collapse each of the five daily groups and each إرسال and استلام subsection under المغسلة and الخياط independently. Windows review comes before Android adaptation.

**Active work** — [Phase 1 foundation and Home shell](../plans/phase-1-foundation.md). Keep current IDs during development and use Arabic on each fresh launch. First review uses fictional data in the Windows shell for the client proposal.

Home is the [product grid](../features/HOME-01-product-grid.md). Use كاشير and a dedicated [المواعيد](../features/DAY-01-today.md) sidebar entry with five stacked groups. Group related screens in a local top tab bar.

During the owner review, exercise the catalog and dedicated product details, date selection under المواعيد, laundry and tailoring send and receive subsections, and the separate product picker in كاشير. Review Windows first, then Android and its compact navigation.
