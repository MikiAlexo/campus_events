# Release checklist — Campus Events and Clubs

First-pass checklist completed for **Milestone 2**. Unchecked items are scheduled for the **Final submission**.

## Identity
- [x] Application ID configured (`edu.aait.campusevents.campus_events_clubs`)
- [x] Initial version and build number set in `pubspec.yaml` (`1.0.0+1`)
- [ ] Custom launcher icon configured
- [ ] Native splash screen configured

## Configuration
- [ ] `development` flavour (Firebase emulators + local REST server) and `production` flavour (live endpoints) with separate application IDs
- [ ] Production endpoints verified and debug logging removed
- [ ] Firestore security rules deployed and tested
- [x] No API keys or `.env` secrets committed in the repository

## Quality
- [x] `flutter analyze --fatal-infos` passes with 0 issues
- [x] Unit and widget tests pass (`flutter test --coverage`: 17/17 passing)
- [ ] Integration tests for main user flows passing (60%+ line coverage target for Final)
- [ ] Full TalkBack and 200% text-scale accessibility audit completed (see `ACCESSIBILITY.md`)
- [x] Offline ticket persistence verified across app restarts (`drift` SQLite)
- [ ] Refused-permission states handled for camera QR scanner (Final)

## Build & Distribution
- [ ] Release keystore generated and backed up outside the repository
- [ ] Signed release `.apk` / `.aab` built for `production` flavour with obfuscation + split debug info
- [ ] Release binary attached to `final` GitHub tag

## Privacy & Release
- [x] First pass of `PRIVACY.md` and data-safety table drafted
- [ ] Final `PRIVACY.md` verified against `AndroidManifest.xml` and Firestore fields
- [ ] User testing completed and documented in `USER_TEST.md`
- [ ] `final` tag pushed and verified on GitHub
