# Testing and acceptance

Select applicable checks in the approved plan. Track results as passed, failed, blocked, not run or not applicable with a reason. Never report checks as passed based only on reading code.

## Before reporting a code change

- Format only changed Dart sources. Use `dart format --output=none --set-exit-if-changed <paths>` to check them.
- Run `flutter analyze`, focused tests such as `flutter test test/<path>` and the full `flutter test` suite where feasible. Record pre-existing failures separately.
- Use unit tests for Cubit transitions, validation, availability, exact payments and repository behavior. Prefer small fakes. Use bloc_test and mocktail where useful.
- Use widget tests for forms, navigation, validation, loading, empty results, failures and retry. Test actual supported platforms for integrations. Use `flutter test integration_test/<file> -d <device-id>` when the test target exists.
- For approved generated code changes, use the repository's configured generator and inspect outputs. Do not manually patch generated code.

## Feature acceptance checklist

- [ ] Each agreed acceptance example has evidence, including prohibited actions and failure paths.
- [ ] Windows reviewed first. Test resizing, keyboard traversal, focus, mouse, table density and preservation of drafts.
- [ ] Android verified next. Test touch, soft keyboard, back navigation, rotation and relevant device capabilities.
- [ ] Verify Arabic RTL and English LTR, Western digits, mixed phone and invoice text, large text and all density modes.
- [ ] Verify local success, restart while offline, reconnect, duplicate retry, stale data and visible conflict handling where applicable.
- [ ] Verify user, role, branch and organization isolation including switch, cache, attachment and backend access.
- [ ] For migrations, test upgrade from existing data, repeatability, reconciliation and recovery in a safe environment.
- [ ] Review changed files, localizations, docs and unintended effects on adjacent workflows. No private data in fixtures, logs or screenshots.

Do not mark a UI feature complete until both platforms meet the agreed criteria. For documentation-only work, check references, scope, consistency and changed files. No app build is required for prose edits alone.
