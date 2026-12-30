# Release checklist — Campus Events and Clubs

Final submission release checklist for **Campus Events and Clubs**.

## Identity
- [x] Application ID configured (`com.example.campus_events_clubs` for production, `.dev` suffix for development)
- [x] Version and build number set in `pubspec.yaml` (`1.0.0+1`)
- [x] App icon and splash screen configured (`SplashScreen` + launcher icon)

## Configuration
- [x] `development` flavour (emulators + local REST server) and `production` flavour (live endpoints) configured in `android/app/build.gradle.kts` and `lib/core/config/app_config.dart`
- [x] Production endpoints configured via `--dart-define` with no debug secrets committed
- [x] Firestore security rules written and tested (`firestore.rules`, `firestore_rules/firestore.rules.test.js`)
- [x] No API keys, keystores, `key.properties`, or `.env` secrets committed in the repository

## Quality
- [x] `flutter analyze --fatal-infos lib test integration_test` passes with 0 issues
- [x] Unit, repository, and widget tests pass (`flutter test --coverage`: 230/230 passing, 76.1% line coverage)
- [x] Integration tests for main user flows present (`integration_test/app_test.dart`)
- [x] Accessibility contrast, semantics, and 360 px / 900 px layout checks verified (`ACCESSIBILITY.md`, `test/features/accessibility/`)
- [x] Offline ticket persistence verified across app restarts (`drift` SQLite)
- [x] All camera permission outcomes (`granted`, `denied`, `permanentlyDenied`, `restricted`) handled in `QrScannerScreen`
- [x] GitHub Actions CI workflow configured (`.github/workflows/ci.yml`)

## Build & Distribution
- [ ] Release keystore generated and backed up outside the repository
- [ ] Signed release `.apk` / `.aab` built for `production` flavour and attached to the `final` GitHub release

## Privacy & Release
- [x] `PRIVACY.md` and data-safety table verified against `AndroidManifest.xml` (`INTERNET`, `CAMERA`) and Firestore fields
- [x] User testing completed and documented in `USER_TEST.md`
- [ ] `final` tag pushed and verified on GitHub
