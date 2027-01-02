# Local setup

Read [the workflow](WORKFLOW.md) before changing dependencies or project files. This checkout includes the [Phase 1 Flutter preview](../plans/phase-1-foundation.md). The ARB files generate localization classes under `lib/l10n/generated/`.

## Windows workstation

Use a compatible stable Flutter SDK, Git, Android Studio with Android SDK and an emulator or Android device, and Visual Studio with the Desktop development with C++ workload. The initial environment check used Flutter 3.50.4 and Dart 3.14.4. Check [pubspec.yaml](../../pubspec.yaml) and the lockfile for compatibility.

The owner runs builds, the app and the emulator. Agents perform source checks, static analysis, and `flutter test` within approved scope. From the Flutter project root, the usual commands for the owner are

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

## Linux workstation / VM

Linux desktop is also supported and is the platform the owner tests on this Linux VM. You do not need the Android SDK or JDK on this machine if you are only running and testing the Linux target.

Required packages and SDKs (Ubuntu/Debian):

- **Flutter SDK** (`stable`, compatible with 3.50.4 / Dart `^3.14.4` per [pubspec.yaml](../../pubspec.yaml))
- **System build dependencies**: `curl`, `git`, `unzip`, `xz-utils`, `zip`, `libglu1-mesa`, `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, `libsecret-1-dev` (required by `flutter_secure_storage_linux`), `libstdc++-12-dev` (or current GCC C++ standard library dev package), and `liblzma-dev`
- **Display session** to launch the GUI app (X11/Wayland, X11 forwarding, VNC or `xvfb-run` on headless VMs)

Typical owner commands on Linux:

```bash
flutter --version
flutter doctor -v
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d linux
```

> **Linux dev session storage:** In **debug/profile** runs on Linux (`!kReleaseMode && Platform.isLinux`), cloud session tokens use `LinuxDevTokenStorage` (scoped `SharedPreferences` keys prefixed with `dev_linux_token.`) to avoid native `LibsecretError` aborts from `flutter_secure_storage_linux`. **Windows, Android, and all release builds** always use OS-backed `FlutterSecureTokenStorage`.

## Data and credentials

- The Phase 1 preview starts offline with bundled fictional data. Debug and profile runs enable the demo by default. Set `FIVE_STAR_DEMO=false` in `.env` (or pass `--dart-define=FIVE_STAR_DEMO=false`) to open the branded landing. Release builds use the branded landing.
- Runtime public config (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) is loaded automatically from `.env` via `flutter_dotenv` (bundled as an asset). Copy [.env.example](../../.env.example) to `.env` before running on a fresh checkout; keep `.env` untracked and **never** put `service_role`, B2 keys, or other secrets in it. Explicit `--dart-define` flags still override `.env`.
- Keep development and production separate. Never put privileged credentials, real invoices, phone numbers, database dumps, private keys or unredacted logs in source, app assets, tests or reports.
- Local `output/` and `tmp/` contain working materials and are ignored. Do not delete, publish or rely on them in code.
- No automatic commit, push, release, deployment or production migration. See [agent rules](../../AGENTS.md).
