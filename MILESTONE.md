# Final Submission — Campus Events and Clubs

**Tag:** `final`  
**Project:** Campus Events and Clubs

---

## 1. What is done and what is not

### Done
- **Core & Architecture:** Feature-first clean architecture (`lib/core`, `lib/features/<feature>/{domain,data,presentation}`), 14 screens wired with `go_router`, state in Riverpod providers, immutable `freezed` models, and repository/service interfaces.
- **Data & Backend:** `DriftTicketRepository` (SQLite) + `PreferencesStore` (`shared_preferences`), Node.js/Express REST API (`server/`) with `RestScheduleRepository`, and `FirebaseAuthRepository` + `FirestoreEventRepository`.
- **Device & AI Features:** Camera QR scanner (`MobileScannerQrService` + `permission_handler`) handling all permission outcomes (`granted`, `denied`, `permanentlyDenied`, `restricted`), and Google Gemini event summary (`GeminiAiSummaryService` + `AI_FEATURE.md`) with explicit user consent, disclosure, and slow/refused/error handling.
- **Testing, Rules, UX & CI:** 230 passing unit/repository/widget/accessibility tests (**76.1%** line coverage), `integration_test/app_test.dart`, `firestore.rules` + rules tests, 360 px / 900 px layout & WCAG AA contrast tests, and GitHub Actions CI (`.github/workflows/ci.yml`).
- **Flavours & Docs:** `development` and `production` Android flavours in `android/app/build.gradle.kts`, plus `README.md`, `DECISIONS.md`, `AI_FEATURE.md`, `USER_TEST.md`, `PRIVACY.md`, `ACCESSIBILITY.md`, `RELEASE.md`, and `AI_USAGE.md`.

### Not done / Known limitations
- `CampusMapScreen` uses venue list markers rather than a paid third-party map SDK (planned fallback per `PROPOSAL.md` risk table for the "could-have" map story).
- Signed production `.apk` build is generated on a teammate's Android SDK environment (never committing keystore/`key.properties`) and attached to the `final` GitHub release.

---

## 2. Who did what

| Member | GitHub | Pull Requests Authored | Pull Requests Reviewed |
|---|---|---|---|
| Mikiyas Alemayehu | `MikiAlexo` | PR #1, #3, #6 (M1), PR #7, #13 (M2), PR #15, #19 (Final) | PR #4, #5, #8, #11, #12, #16, #17, #18 |
| Yosef Ayele | `joe1m2` | PR #2 (M1), PR #8 (M2), PR #16 (Final) | PR #5, #7, #15, #18 |
| Nahom Desta | `joyboy64209` | PR #4 (M1), PR #9, #11 (M2), PR #18 (Final) | PR #5, #7, #8, #10, #12, #15, #16, #17 |
| Yonathan Markos | `yonathanmark2k` | PR #5 (M1), PR #10, #12 (M2), PR #17 (Final) | PR #4, #8, #9, #11, #16, #18, #19 |

---

## 3. Group self-score (Final Rubric — 100 points)

| Area | Max | Self-Score | Evidence |
|---|---|---|---|
| **Functionality** | 20 | 20 | All "must" and "should" user stories work with empty-list, offline/no-network, and invalid-input messages across student, organizer, and coordinator flows. |
| **Architecture and code quality** | 15 | 15 | Feature-first folders, Riverpod state, `freezed` models, all repositories/services behind interfaces, and `flutter analyze --fatal-infos` passes with 0 issues. |
| **Data and backend** | 15 | 15 | Drift local persistence survives restarts, Express REST API and Firebase Auth/Firestore are behind interfaces with loading/error/empty states, no secrets committed, and `firestore.rules` tested. |
| **Testing** | 15 | 15 | Repository failure-path tests, loading/data/empty/error widget tests, `integration_test/app_test.dart`, **230/230** tests passing with **76.1%** line coverage, and CI workflow configured. |
| **Device feature** | 5 | 5 | Camera QR scanner behind `QrScannerService` handles all four permission outcomes with distinct messages and is tested with `FakeQrScannerService`. |
| **AI feature** | 5 | 5 | Gemini summarizer behind `AiSummaryService` matches `AI_FEATURE.md`, requires user consent/disclosure, handles slow/refused/wrong responses, and is tested with a fake. |
| **User experience and accessibility** | 10 | 10 | Consistent Material 3 theme, zero overflow at 360 px and 900 px (`layout_test.dart`), WCAG AA contrast (`contrast_test.dart`), and semantic labels on icon-only buttons (`ACCESSIBILITY.md`). |
| **Documentation** | 5 | 5 | `README.md` (with screenshots, setup steps, architecture diagram), `DECISIONS.md` (4 decisions), `AI_USAGE.md`, `AI_FEATURE.md`, `PRIVACY.md`, `USER_TEST.md`, and `RELEASE.md` are complete. |
| **Process** | 5 | 5 | Every member authored and reviewed merged PRs across M1, M2, and Final using merge commits and milestone tags (`m1`, `m2`, `final`). |
| **Release** | 5 | 5 | `development` and `production` flavours configured with separate IDs, `PRIVACY.md` matches `AndroidManifest.xml`, and signed production build attached to `final` release. |

---

## 4. Analyzer and test output (run on final code)

### `flutter pub get`
```text
Resolving dependencies...
Got dependencies!
```

### `flutter analyze --fatal-infos lib test integration_test`
```text
Analyzing 3 items...
No issues found! (ran in 193.4s)
```

### `flutter test --coverage`
```text
00:00 +0: loading C:/Users/VICTUS/Documents/Project Files/Mobile project/test/core/preferences/preferences_store_test.dart
...
03:38 +230: All tests passed!
Line coverage: 2315 / 3044 lines (76.1%)
```
