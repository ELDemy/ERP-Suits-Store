# Local setup

Read [the workflow](WORKFLOW.md) before changing dependencies or project files. This checkout includes the [Phase 1 Flutter preview](../plans/phase-1-foundation.md). The ARB files generate localization classes under `lib/l10n/generated/`.

## Windows workstation

Use a compatible stable Flutter SDK, Git, Android Studio with Android SDK and an emulator or Android device, and Visual Studio with the Desktop development with C++ workload. The initial environment check used Flutter 3.50.4 and Dart 3.14.4. Check [pubspec.yaml](../../pubspec.yaml) and the lockfile for compatibility.

The owner runs builds, the app, tests and the emulator. Agents perform source and static checks only. From the Flutter project root, the usual commands for the owner are

```powershell
flutter --version
flutter doctor -v
flutter devices
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d windows
```

For Android, start the emulator or connect a device and substitute the ID listed by `flutter devices` in `flutter run -d <device-id>`. Run only the commands appropriate to the approved task. Review any changes to the lockfile and generated registrants.

## Data and credentials

- The Phase 1 preview starts offline with bundled fictional data. Debug and profile runs enable the demo by default. Pass `--dart-define=FIVE_STAR_DEMO=false` to open the branded landing. Release builds use the branded landing.
- Keep development and production separate. Never put privileged credentials, real invoices, phone numbers, database dumps, private keys or unredacted logs in source, app assets, tests or reports.
- Local `output/` and `tmp/` contain working materials and are ignored. Do not delete, publish or rely on them in code.
- No automatic commit, push, release, deployment or production migration. See [agent rules](../../AGENTS.md).
