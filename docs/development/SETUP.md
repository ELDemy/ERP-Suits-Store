# Local setup

Read [the workflow](WORKFLOW.md) before changing dependencies or project files. The checkout starts with the Flutter counter example. Planned packages in the architecture are not yet installed.

## Windows workstation

Use a compatible stable Flutter SDK, Git, Android Studio with Android SDK and an emulator or Android device, and Visual Studio with the Desktop development with C++ workload. The initial environment check used Flutter 3.50.4 and Dart 3.14.4. Check [pubspec.yaml](../../pubspec.yaml) and the lockfile for compatibility.

From the Flutter project root, the usual development commands are

```powershell
flutter --version
flutter doctor -v
flutter devices
flutter pub get
flutter analyze
flutter test
flutter run -d windows
```

For Android, start the emulator or connect a device and substitute the ID listed by `flutter devices` in `flutter run -d <device-id>`. Run only the commands appropriate to the approved task. Review any changes to the lockfile and generated registrants.

## Data and credentials

- No live backend is needed for the starter. Use synthetic fixtures for development. Document approved configuration names and migration commands here when backend work begins.
- Keep development and production separate. Never put privileged credentials, real invoices, phone numbers, database dumps, private keys or unredacted logs in source, app assets, tests or reports.
- Local `output/` and `tmp/` contain working materials and are ignored. Do not delete, publish or rely on them in code.
- No automatic commit, push, release, deployment or production migration. See [agent rules](../../AGENTS.md).
