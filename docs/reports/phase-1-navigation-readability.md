# UX-02 Navigation and readability review

**Awaiting owner verification** · [Approved scope](../plans/phase-1-navigation-readability.md)

The sidebar and compact bar share the four destinations and a gold background behind the selected icon and label. More owns the Settings route and accepts the old `/settings` link. The shared catalog uses theme borders and larger wrapping text. The 1920 × 1080 reference remains in place.

## Static evidence

Flutter generated Arabic and English resources from ARB. Static analysis with `flutter analyze --no-pub` passed. Widget tests are prepared for the owner. The compact layout is available for narrow Windows review ahead of device-specific Android checks.

## Owner checks

1. Run `flutter test test/widget_test.dart` and review Windows at 1280 × 720 and 1920 × 1080. Check Arabic text, panel spacing, gold focus outlines and product names, sizes and prices. Use Tab, Enter and the mouse in the expanded and collapsed sidebar.
2. Open المزيد → الإعدادات. Change to English, resize through 720 and use Back. More should stay gold until another destination is selected. Confirm Home search, product details, appointment selections and the Cashier picker survive switching and resizing.
3. Narrow Windows to 380 and 320 logical pixels. Check all four labels in both languages, enlarged text, the preview flag, the last product and the floating bar. Check the four destinations with keyboard focus and reduced motion.
4. After Windows confirmation, review Android touch targets, system Back, keyboard entry, gesture insets, the final product and the same navigation sequence. Record owner feedback before closing the feature.

Builds, widget tests and both runtime reviews await the owner. Changes are uncommitted.
