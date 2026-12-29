# Design system

Use a light, professional workspace with a black navigation area, ivory canvas, white content panels and restrained champagne selection accents. Five Star supplies the black-and-white logo. Keep the organization name, logo and brand colors configurable. The product shares typography, interaction patterns and semantic meanings across clients.

## Theme and tokens

Define the theme once through Flutter theme data, component themes and extensions for custom semantic colors, density and spacing. Pass brand tokens (name, logo, primary and accent colors) through a typed `BrandConfig` feeding `AppTheme`, defaulting to Five Star, with a sample second brand toggle inside the dev-only playground to verify nothing is hardcoded. Feature screens consume named styles. Avoid raw colors, ad hoc font sizes and repeated button decoration.

| Role | Five Star starting value |
| --- | --- |
| Navigation and primary action | `#101010` and `#191919` |
| Selection accent and darker accent text | `#C7A76E` and `#80612E` |
| Workspace and surface | `#F6F5F2` and `#FFFFFF` |
| Border, main and supporting text | `#E5E4DF`, `#191919` and `#636363` |
| Success, warning, error and information | `#166441`, `#8B4B03`, `#9B3232` and `#365D95` |
| Spacing in logical pixels | 4, 8, 12, 16, 24, 32, 48 |
| Radius in logical pixels | Badge 6, input and button 8, panel **11**, dialog 16, bottom sheet 20 |

Use thin borders, restrained shadows, short transitions and one Lucide-style icon family. Pair every status with a label or icon. Keep destructive actions visually distinct and keyboard focus visible. Check foreground contrast with each actual background and configured brand. Use gold sparingly. Prioritize one main action per form.

Use the light card border for idle text fields, unselected chips and the inactive catalog filter button. Keep the darker gold focus and selection outlines. Place passive field-identity icons (user, phone, banknote, search, calendar) in `prefixIcon` at the start edge (right in RTL, left in LTR); reserve `suffixIcon` for units/currency (`EGP` / `ج.م.`), interactive actions (clear, visibility toggle, scanner, picker), and status indicators.

## Typography and responsiveness

The owner and agent are designing the interface together through working previews. We have no fixed design canvas. The owner set the ScreenUtil reference to 1920 × 1080 logical pixels. Review Arabic typography at different window sizes in the playground.

Use IBM Plex Sans Arabic with compatible Latin glyphs. Verify font files, weights, offline availability and distribution rights before shipping. Use logical pixels. Initial reference bounds below apply to design sizing before user accessibility scaling.

| Role | Minimum | Reference | Maximum |
| --- | ---: | ---: | ---: |
| Display | 28 | 32 | 36 |
| Page title | 24 | 28 | 32 |
| Section title | 18 | 20 | 24 |
| Card title | 16 | 18 | 20 |
| Body and button | 14 | 16 | 18 for body, 17 for button |
| Table content | 13 | 14 | 16 |
| Caption | 12 | 13 | 14 |

- Use theme sizes of 28, 20 and 16 logical pixels for page headings, section headings and body text in the approved preview. Reserve the 1920 × 1080 ScreenUtil reference for dimensional work. Keep accessibility scaling enabled.
- Flutter applies system text scaling once. Do not manually apply accessibility scaling to a font size and then scale it again in a Text widget. Allow content to grow.
- Use `MediaQuery.sizeOf` for the window and `LayoutBuilder` for local constraints. Choose composition by available width. Preserve drafts, selection, scroll position and focus where appropriate during resize.
- Initial width bands are compact below 600, medium 600–839, expanded 840–1199 and large from 1200 for page content and grid columns. The sidebar-to-floating-bar navigation switch remains at **720 logical pixels**. Validate these against actual Arabic content. Collapse panels before squeezing columns.
- Localize through Arabic and English ARB resources. Use directional alignment and padding, RTL-aware navigation and LTR isolation for identifiers as needed. **All text fields follow app directionality** (starting from the right in RTL mode and left in LTR mode). Both languages display `0123456789`. Accept Arabic digit input and normalize numeric fields without dropping phone leading zeroes. **Display EGP amounts as whole pounds by default; show piastres only when a discount produces a fractional amount.** Test amounts, invoice references, dates, times and PDFs in both directions.

## Display density

Provide Compact (مدمج), Comfortable (عادي) and Spacious (واسع). Starting table-row heights are **Compact 44 / Comfortable 56 / Spacious 68 logical pixels**. Let rows grow for large text, wrapping and accessibility.

Density adjusts table row minimums, gaps and form padding consistently. Preserve readable typography, touch targets, visible focus and all actions. Keep density independent of language, text scaling and permissions. Persist the choice locally per device in Phase 2 using `shared_preferences` (no sync yet; reusable for small local key-value preferences) and scope it per employee on that device once authentication lands in Phase 3.

## Motion and loading

Every screen needs a shimmer suited to its layout. Reserve the space of expected cards, rows or form controls while their data loads. Render ready content immediately. Keep usable cached content on screen during refresh. Stop shimmer on success, empty results, error or disposal. Provide an accessible loading announcement and exclude placeholder shapes from navigation. Honor reduced motion with static placeholders and immediate transitions.

Use a 180 ms fade on destination and detail changes and a 140 ms transition for changed results, cart contents and daily lists. Preserve query, focus, scroll, selection and drafts. Honor reduced motion. Use the shared `PageContent` loading state for initial waits and `shimmerFrame` for local images before the first available frame. The demo data is synchronous.

## Desktop and mobile

Use the gold selected destination treatment on the existing dark sidebar. Keep the demo badge on wide screens. In compact layouts place the compact logo on the left and a single right-aligned heading in both languages. Use the branch name on Home and the page title elsewhere. Frame the compact mark in a rounded black rectangle with a gold bevel, a soft highlight and a shadow below it. Let the logo settle from a slight tilt once over 420 ms. Show the final position immediately for reduced motion. Back is the only header action. Put it at the far right beside the title. Keep screen actions in the content. Five Star uses `assets/branding/five_star_logo.jpg` in compact layouts and the existing banner in the wide sidebar. Place the language control in الإعدادات.
- Make displayed information selectable and copyable. Preserve normal keyboard, mouse and touch activation of controls. Selecting a product code must leave the employee on the current screen.
- Try a single elevated content surface inside the workspace with a narrow margin and subtle shadow, inspired by Kash Fawrey. Keep the existing panel radius. Review the trial on Windows before adopting it more widely.
- Use a subtle neutral shade close to the workspace color for appointment rows, section backgrounds and status chips. Keep status words readable. Product titles use the theme’s darker gold for contrast on white.
- Use the sidebar for top-level destinations. Within grouped destinations, switch between related screens with a horizontal tab bar below the global top bar. Keep product search and filters on Home. Appointments uses five vertically stacked sections on a single page.
- Windows first. Use a collapsible sidebar on the leading edge, persistent branch, user, notifications and sync controls, searchable lists and details alongside each other where space permits. In Phase 2 establish baseline keyboard behavior (Tab/Shift+Tab focus order, visible gold focus ring, Escape to close dialogs/sheets, Enter to submit safe forms), hover, mouse scrolling and copy/paste. Defer app-wide hotkeys until feature workflows exist.
- At 720 logical pixels and up use the leading sidebar. Below 720 use the floating bar. Both show الرئيسية, المواعيد, كاشير and المزيد in reading order. More lists available secondary destinations, starting with Settings. Fill the entire selected item with champagne gold and use a dark Lucide icon and bold dark label. Use light icons and labels on black for the other destinations. Allow labels to grow and reflow. See the [navigation plan](../plans/phase-1-navigation-readability.md).
- Android follows for the same feature. Use touch-first controls, full-screen forms, detail routes, appropriate bottom sheets and predictable back navigation. Support camera and sharing where relevant.
- A narrow desktop window must remain usable with a keyboard. A wide tablet still needs touch targets. Keep the same actions, validations and state across presentations.

Verify the [component catalog](COMPONENT_CATALOG.md) in a development-only playground before expanding new patterns across features.
