# Milestone 2 — Data, Backend, Tests

**Tag:** `m2`  
**Project:** Campus Events and Clubs

---

## 1. What is done and what is not

### Done
- **Local persistence:**
  - `DriftTicketRepository` (`drift` SQLite in `lib/features/tickets/data/`) persists registrations and digital QR tickets across app restarts.
  - `PreferencesStore` (`shared_preferences` in `lib/core/preferences/`) persists selected event category filter, theme mode, and notification settings.
- **REST web service:**
  - Custom Node.js/Express server in `server/` (`GET /api/health`, `/api/calendar`, `/api/bookings`, `/api/bookings/conflicts`).
  - `RestScheduleRepository` and `ScheduleBookingDto` behind `ScheduleRepository`, throwing typed `NetworkException` errors, with loading, error (retry), and empty states in `DepartmentScheduleScreen`.
- **Firebase (Auth & Cloud Firestore):**
  - `FirebaseAuthRepository` behind `AuthRepository` (email/password sign-in, registration, sign-out) wired to `LoginScreen` and `ProfileScreen`.
  - `FirestoreEventRepository` behind `EventRepository` wired to `HomeScreen`, `EventDetailsScreen`, `OrganizerDashboardScreen`, and `CreateEditEventScreen` with loading, error, and empty states.
- **Tests, README, and Checklists:**
  - Repository tests (with fakes/mocks/in-memory Drift) and user-flow widget tests (`17/17` passing).
  - Updated `README.md` with step-by-step setup instructions.
  - First pass of `RELEASE.md`, `PRIVACY.md`, and `ACCESSIBILITY.md` added to the repository root.

### Not done yet (scheduled for Final submission)
- Real device camera QR scanning (`mobile_scanner`) with all permission outcomes handled.
- Google Gemini AI event summary integration behind a service interface with consent/disclosure.
- `development` and `production` build flavours, GitHub Actions CI, TalkBack accessibility audit, and signed release `.apk`/`.aab` build.
- Raising line test coverage from 39.1% to the 60%+ Final submission target.

---

## 2. Who did what

| Member | GitHub | Pull Requests Authored | Pull Requests Reviewed |
|---|---|---|---|
| Mikiyas Alemayehu | `MikiAlexo` | PR #7 (`chore/m2-setup`), PR #13 (`docs/m2-milestone`) | Reviewed & merged PR #8, PR #11, PR #12 |
| Yosef Ayele | `joe1m2` | PR #8 (`feature/m2-rest-schedule`) | PR #7 (Approved) |
| Nahom Desta | `joyboy64209` | PR #9, PR #11 (`feat/firebase-auth-events-m2`) | PR #7, PR #8, PR #10, PR #12 (Approved) |
| Yonathan Markos | `yonathanmark2k` | PR #10, PR #12 (`feat/m2-local-persistence-tests`) | PR #8, PR #9, PR #11 (Approved) |

---

## 3. Group self-score (Mini-rubric — 10 points)

| Criterion | Max | Self-Score | Evidence |
|---|---|---|---|
| Local persistence correct across restarts | 2 | 2 | `DriftTicketRepository` stores registrations and tickets in SQLite (`app_database.dart`) and `PreferencesStore` persists user filters/settings in `shared_preferences`. |
| REST and Firebase sources each behind an interface; error and loading states handled | 2 | 2 | `RestScheduleRepository`, `FirebaseAuthRepository`, and `FirestoreEventRepository` implement domain interfaces with `AppException` error handling and loading/error/empty UI states. |
| Data-layer and flow tests passing | 2 | 2 | All 17 unit, repository (with fakes/in-memory Drift), and widget flow tests pass via `flutter test --coverage`. |
| README setup steps work on a TA's machine | 1 | 1 | `README.md` documents Flutter, `build_runner`, `server/` Express API startup, and Android `--dart-define` instructions. |
| Individual oral check (recorded per member) | 3 | — | Pending TA oral check in the lab following the Milestone 2 deadline. |

---

## 4. One thing we will change before Final submission

We will verify every branch with `flutter analyze --fatal-infos` and `flutter test` before opening PRs and expand integration/widget tests earlier so we comfortably exceed the 60% coverage requirement before the Final deadline.

---

## 5. Analyzer and test output (run on final code)

### `flutter analyze --fatal-infos`
```text
Analyzing Mobile project...
No issues found! (ran in 61.9s)
```

### `flutter test --coverage`
```text
00:00 +0: loading C:/Users/VICTUS/Documents/Project Files/Mobile project/test/features/coordinator/rest_schedule_repository_test.dart
...
00:02 +17: All tests passed!
Line coverage: 361 / 924 lines (39.1%)
```
