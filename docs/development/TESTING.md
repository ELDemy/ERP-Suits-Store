# Testing and acceptance

Select applicable checks in the approved plan. Track results as passed, failed, blocked, not run or not applicable with a reason. Never report checks as passed based only on reading code.

## Agent checks and test preparation

- Format only changed Dart sources. Use `dart format --output=none --set-exit-if-changed <paths>` to check them.
- Run static analysis with `flutter analyze` as appropriate and record pre-existing failures separately. The owner executes tests, builds and app launches and operates devices or emulators.
- Use unit tests for Cubit transitions, validation, availability, exact payments and repository behavior. Prefer small fakes. Use bloc_test and mocktail where useful.
- Prepare widget tests for forms, navigation, validation, loading, empty results, failures and retry. Include matching test commands and target platforms in the handoff for the owner.
- For approved generated code changes, use the repository's configured generator and inspect outputs. Do not manually patch generated code.

## Owner runtime acceptance checklist

- [ ] For every screen, check a delayed load with a matching shimmer and a reduced-motion static fallback. Verify immediate content appears straight away, cached content remains usable, and empty, ready and error states stop the animation.

- [ ] Each agreed acceptance example has evidence, including prohibited actions and failure paths.
- [ ] Windows reviewed first. Test resizing, keyboard traversal, focus, mouse, table density and preservation of drafts.
- [ ] Android verified next. Test touch, soft keyboard, back navigation, rotation and relevant device capabilities.
- [ ] Verify Arabic RTL and English LTR, Western digits, mixed phone and invoice text, large text and all density modes.
- [ ] Verify local success, restart while offline, reconnect, duplicate retry, stale data and visible conflict handling where applicable.
- [ ] Verify user, role, branch and organization isolation including switch, cache, attachment and backend access.
- [ ] For migrations, test upgrade from existing data, repeatability, reconciliation and recovery in a safe environment.
- [ ] Review changed files, localizations, docs and unintended effects on adjacent workflows. No private data in fixtures, logs or screenshots.

Do not mark a UI feature complete until both platforms meet the agreed criteria. For documentation-only work, check references, scope, consistency and changed files. No app build is required for prose edits alone.
