# Design system

Use a light, professional workspace with a black navigation area, ivory canvas, white content panels and restrained champagne selection accents. Five Star supplies the black-and-white logo. Keep the organization name, logo and brand colors configurable. The product shares typography, interaction patterns and semantic meanings across clients.

## Theme and tokens

Define the theme once through Flutter theme data, component themes and extensions for custom semantic colors, density and spacing. Feature screens consume named styles. Avoid raw colors, ad hoc font sizes and repeated button decoration.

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

## Typography and responsiveness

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

- Centralize bounded ScreenUtil typography in the theme. Choose design references in the playground. No scattered `.sp` in screens. Use dimension scaling selectively for illustrations and spacing.
- Flutter applies system text scaling once. Do not manually apply accessibility scaling to a font size and then scale it again in a Text widget. Allow content to grow.
- Use `MediaQuery.sizeOf` for the window and `LayoutBuilder` for local constraints. Choose composition by available width. Preserve drafts, selection, scroll position and focus where appropriate during resize.
- Initial width bands are compact below 600, medium 600–839, expanded 840–1199 and large from 1200. Validate these against actual Arabic content. Collapse panels before squeezing columns.
- Localize through Arabic and English ARB resources. Use directional alignment and padding, RTL-aware navigation and LTR isolation for identifiers as needed. Both languages display `0123456789`. Accept Arabic digit input and normalize numeric fields without dropping phone leading zeroes. Test amounts, invoice references, dates, times and PDFs in both directions.

## Display density

Provide Compact (مدمج), Comfortable (عادي) and Spacious (واسع). Comfortable is the starting default with **56 logical pixels** for a standard table row. Let rows grow for large text, wrapping and accessibility. The exact compact and spacious values remain open for the playground.

Density adjusts table row minimums, gaps and form padding consistently. Preserve readable typography, touch targets, visible focus and all actions. Keep density independent of language, text scaling and permissions. Persist the choice across restarts. Agree whether the preference follows an employee across devices before coding.

## Desktop and mobile

- Keep the reviewed Phase 1 palette and sidebar styling. Keep the fictional-data flag visible on both layouts. Place the language control in الإعدادات.
- Make displayed information selectable and copyable. Preserve normal keyboard, mouse and touch activation of controls. Selecting a product code must leave the employee on the current screen.
- Try a single elevated content surface inside the workspace with a narrow margin and subtle shadow, inspired by Kash Fawrey. Keep the existing panel radius. Review the trial on Windows before adopting it more widely.
- Use a subtle neutral shade close to the workspace color for appointment rows, section backgrounds and status chips. Keep status words readable. Product titles use the theme’s darker gold for contrast on white.
- Use the sidebar for top-level destinations. Within grouped destinations, switch between related screens with a horizontal tab bar below the global top bar. Keep product search and filters on Home. Appointments uses five vertically stacked sections on a single page.
- Windows first. Use a collapsible sidebar on the leading edge, persistent branch, user, notifications and sync controls, searchable lists and details alongside each other where space permits. Support keyboard traversal, Enter when safe, Escape, hover, mouse scrolling, copy and paste and visible shortcuts. Confirm exact bindings and conflict handling.
- Android follows for the same feature. Use touch-first controls, bottom navigation with a more menu, full-screen forms, detail routes, appropriate bottom sheets and predictable back navigation. Support camera and sharing where relevant.
- A narrow desktop window must remain usable with a keyboard. A wide tablet still needs touch targets. Keep the same actions, validations and state across presentations.

Verify the [component catalog](COMPONENT_CATALOG.md) in a development-only playground before expanding new patterns across features.
