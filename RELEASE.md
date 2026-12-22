# Release checklist — Campus Events & Clubs

First pass, 2026-12-22 (branch `feature/m2-local-persistence-tests`).
Tick a box only when the item is true for the current code.

## Identity

- [x] App title is set: "Campus Events & Clubs" (`lib/main.dart`).
- [x] Version and build number come from `pubspec.yaml`: `1.0.0+1`.
- [ ] Application id is final. It is still the placeholder
  `com.example.campus_events_clubs` (`android/app/build.gradle.kts`).
- [ ] Launcher icon and splash screen are custom. The launcher label is
  still `campus_events_clubs` (`android/app/src/main/AndroidManifest.xml`).

## Configuration

- [ ] `development` and `production` flavours exist. No product flavours
  are defined in `android/app/build.gradle.kts`.
- [x] The schedule API base URL can be set at build time with
  `--dart-define=SCHEDULE_API_BASE_URL=...`
  (`lib/features/coordinator/data/rest_schedule_repository.dart`).
  The default is `http://localhost:3000` (development only).
- [ ] Production endpoints are set and tested. Firebase is initialised
  with `lib/firebase_options.dart` and `android/app/google-services.json`.
- [x] No `print` calls in `lib/` (`avoid_print` lint is on and
  `flutter analyze --fatal-infos` is clean).
- [ ] Firestore security rules are deployed. No rules file is in the repo.
- [ ] No secrets in the app. No service-account keys or API secrets are in
  the repo, but `android/app/google-services.json` is committed and should
  be checked before the final submission.

## Quality

- [x] `flutter analyze --fatal-infos` is clean.
- [x] `flutter test` passes (112 tests on 2026-12-22).
- [x] Local persistence works without network: RSVPs and tickets are saved
  in drift SQLite and shown in My Tickets / Offline Tickets
  (`lib/features/tickets/data/drift_ticket_repository.dart`).
- [x] Home category filter, theme mode and notification switch persist in
  `shared_preferences` (`lib/core/preferences/preferences_store.dart`).
- [x] Light and dark themes exist and the user can choose System / Light /
  Dark on the Profile screen (`lib/core/theme/app_theme.dart`).
- [ ] Both themes were checked by eye on a device.
- [ ] Large fonts (200 % text scale) were checked on a device.
- [ ] Every language was checked. The app is English only; there is no
  `l10n` setup yet.
- [ ] The accessibility audit with TalkBack is finished. `ACCESSIBILITY.md`
  is a first-pass code review only; no device audit was done.
- [ ] Refused permissions were checked. The main manifest declares no
  runtime permissions yet.

## Build

- [ ] Release signing is set up. The release build still uses the debug
  signing config (`android/app/build.gradle.kts`).
- [ ] A keystore exists outside the repo, `android/key.properties` is
  filled, and the keystore is backed up in two places.
- [ ] Release build uses `--obfuscate --split-debug-info=build/symbols`
  and the symbols are kept.
- [ ] APK / app bundle size was checked.

## Privacy

- [x] `PRIVACY.md` is written from the code: permissions, Firestore
  fields, REST requests, drift tables and `shared_preferences` keys.
- [ ] Every gap listed in `PRIVACY.md` is fixed or accepted (account
  deletion, Firestore rules, notifications switch without notifications,
  HTTP in development).
- [ ] The group reviewed `PRIVACY.md` and the data-safety table.

## Distribution

- [ ] A store track or a signed APK shared directly is chosen.
- [ ] Testers have install steps (allow install from unknown sources, or
  the internal test link).
- [ ] The signed build is installed and used on a test phone.

## After release

- [ ] Crash reporting is enabled (for example Firebase Crashlytics).
- [ ] Tester feedback is collected and triaged.
- [ ] The final commit is tagged `final` with the signed build attached
  (only when the group decides to release).
