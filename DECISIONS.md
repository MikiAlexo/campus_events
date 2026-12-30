# Architecture Decisions — Campus Events and Clubs

This file records the main architecture decisions of the project. Each entry
states the context, the decision, the reasons, the alternatives we did not
choose, and the consequences.

---

## 1. Riverpod for state management and `freezed` for models

**Context.** The app has many screens that read the same data (events, the
current user, tickets, filter state). Widgets must show loading, data, empty,
and error states for each data source.

**Decision.** Use `flutter_riverpod` for dependency injection and state, and
`freezed` for immutable domain models (`User`, `Event`, `Club`, `Venue`,
`Registration`, `Ticket`).

**Reasons.**
- Providers are the single place where repositories are wired and overridden.
  Tests replace a real repository with a fake by one provider override, with no
  global singletons.
- `AsyncValue` gives one pattern for loading, data, and error in every screen,
  so every data-loading screen has the same four states.
- `freezed` gives `copyWith`, value equality, and safe `toString` without
  hand-written code. It also makes the test doubles and `EventFilter` simpler.
- Riverpod does not need `BuildContext`, so controller logic (RSVP, QR
  check-in, auth, event editor) is easy to unit test.

**Alternatives not chosen.**
- `Provider` / `Bloc`: more boilerplate for this number of screens.
- Plain `setState` and constructor injection: no simple way to override
  repositories in widget tests or to share live streams across screens.

**Consequences.**
- Every screen that loads data takes a provider dependency, and tests must
  override `preferencesStoreProvider` (it throws when not overridden).
- Generated `*.freezed.dart` files are committed. After a model change, run
  `dart run build_runner build`.

---

## 2. Drift (SQLite) for offline tickets; `shared_preferences` for small settings

**Context.** Story 5 (must) says students must show their ticket at the venue
even when campus Wi-Fi is down. Registering for an event and issuing a ticket
must work offline and survive an app restart. Separately, the app stores a few
small settings: last selected category, theme mode, and notification toggle.

**Decision.** Store registrations and tickets in a local SQLite database via
`drift` (`LocalDatabase`, `DriftTicketRepository`). Store the small settings
through a typed `PreferencesStore` wrapper over `shared_preferences`.

**Reasons.**
- Tickets are relational data: a ticket belongs to a registration, and a
  registration has a unique `(userId, eventId)` pair. SQLite enforces the
  uniqueness and lets the watch queries join tickets to registrations.
- Drift queries can be watched as streams. A new RSVP updates `MyTicketsScreen`
  and `OfflineTicketsScreen` at once without manual refresh.
- `shared_preferences` is the right size for single key/value settings. Using
  SQLite for them would add a table and migrations for no benefit.
- The database sits behind the `TicketRepository` interface. Widget tests use
  `FakeTicketRepository`, and repository tests use an in-memory Drift database
  (`LocalDatabase.memory()`) or a temporary file to test restart persistence.

**Alternatives not chosen.**
- Only `shared_preferences` for tickets: no relational constraints, and JSON
  blobs get fragile as the ticket model grows.
- Only Cloud Firestore for tickets: breaks the offline requirement.
- `sqflite`: more raw SQL and no stream queries or code generation.

**Consequences.**
- The database has a schema version. A table change needs a Drift migration
  and a new `build_runner` run.
- Database errors are mapped to `StorageException`, so screens show
  "Could not load ..." messages with a Retry action instead of crashing.

---

## 3. Firebase Auth + Cloud Firestore for identity and events; Express REST for the department schedule

**Context.** Students and organizers need accounts and live event listings
that change for all users. The department coordinator needs the official
academic calendar and room bookings, which come from a separate service that
is not part of the mobile app. The proposal lists Firebase, a custom REST API,
and local persistence as the three data sources.

**Decision.** Use Firebase Auth for identity, Cloud Firestore for events, clubs,
and venues, and the custom Node.js/Express server in `server/` for the
department schedule and venue conflict check.

**Reasons.**
- Firebase Auth gives secure password handling, account creation, and a live
  user stream without a custom auth server. We do not store passwords.
- Firestore's real-time snapshots fit live event postings: an organizer's
  change reaches all users without polling.
- The schedule and room-booking data has a different owner (department
  administration) and a different shape (calendar plus bookings with
  conflict detection). A small REST service with its own JSON contract keeps
  that concern out of Firestore, and the coordinator screen can run against
  the local Express server during development.
- Each source is behind a domain interface: `AuthRepository`,
  `EventRepository`, `ScheduleRepository`, and `TicketRepository`. Screens
  never import a Firebase, HTTP, or Drift type directly.

**Alternatives not chosen.**
- Put the schedule data in Firestore: mixes department-owned data with club
  events, and drops the REST requirement from the proposal.
- Use a single REST API for everything: no real-time updates and more auth
  work.
- In-memory data only: fails the cross-user and offline requirements.

**Consequences.**
- The app needs `firebase_options.dart` and, for iOS/Android, the Firebase
  config files. Tests and demos without Firebase use the in-memory
  repositories and `DriftTicketRepository`.
- The schedule screen needs the REST server to be running. A network failure
  shows a clear message with a Retry button.
- The repository layer maps Firebase, HTTP, and SQLite errors into typed
  `AppException` values (`AuthException`, `NetworkException`,
  `StorageException`) so the UI can show a specific message.

---

## 4. Camera QR scanning behind `QrScannerService`

**Context.** Story 6 (should) asks organizers to check in attendees with the
phone camera. Camera permission has several outcomes: granted, denied,
permanently denied (the OS no longer shows the prompt), and restricted (for
example by device policy). Camera plugins do not work in widget tests.

**Decision.** Define `QrScannerService` in the domain layer and implement it
with `mobile_scanner` and `permission_handler` in `MobileScannerQrService`.
Store the permission state in Riverpod (`qrScannerPermissionProvider`) and
expose the camera preview through an overridable
`qrCameraPreviewBuilderProvider`.

**Reasons.**
- One interface for permission check, permission request, and "open device
  settings". A fake covers every outcome in unit and widget tests without a
  camera.
- The permission outcomes are mapped with one small function
  (`mapPermissionStatus`) that is unit tested directly.
- Each outcome has its own message and action: denied shows "Allow Camera",
  permanently denied shows "Open Settings" and a message when settings do not
  open, restricted shows an explanation. Manual QR entry is always visible, so
  check-in never stops because of the camera.
- The screen re-checks permission when the app resumes, so returning from
  settings updates the screen without a manual refresh.

**Alternatives not chosen.**
- Call the plugin directly from the widget: not testable without a camera,
  and permission logic mixes with UI code.
- Only show the camera and let it fail: a blocked permission would look like a
  broken screen with no explanation.

**Consequences.**
- The app declares the camera permission. `PRIVACY.md` lists why it is used,
  and `Info.plist` has `NSCameraUsageDescription`.
- Real camera scanning and TalkBack must still be checked on a physical
  device; widget tests use a fake preview.

---

## 5. `go_router` for navigation

**Context.** The app has 14 screens, a bottom navigation shell with five
branches, and nested routes such as
`/events/:id/rsvp-confirm` and `/organizer/events/:id/edit`.

**Decision.** Use `go_router` with a `StatefulShellRoute.indexedStack` for the
five main tabs and nested `GoRoute` entries for detail screens.

**Reasons.**
- The URL-like paths match the screen structure and pass ids in the path
  (`eventId`), so each screen receives its id as a plain constructor
  parameter.
- The shell keeps each tab's state, so switching tabs does not lose the list
  scroll or filter.
- Deep links and the router configuration live in one file
  (`lib/core/router/app_router.dart`), and widget tests can use the same
  router with in-memory repositories.

**Alternatives not chosen.**
- Navigator 1.0 with named routes: manual nested route handling and no shell
  support.

**Consequences.**
- Screens navigate with `context.go` to replace the current screen and
  `context.push` to open a detail screen with a back button.

---

## 6. Test strategy: in-memory data plus fakes over interfaces

**Context.** The Final checks require an integration test of the main user
stories, failure-path tests for every repository, loading/data/empty/error
widget tests for every data-loading screen, and line coverage of at least 60%.

**Decision.** Keep real implementations behind interfaces, and test each
layer at the level where it is cheapest to control:
- Repository tests use the in-memory repositories, fake gateways, HTTP mocks,
  and Drift with a temporary SQLite file.
- Widget tests override repository providers with fakes that can delay,
  fail, or emit data on demand.
- `test/features/tickets/ticket_flow_test.dart` runs the full
  splash → sign-in → details → RSVP → tickets → offline tickets flow with the
  real router, and `integration_test/app_test.dart` covers the same flow on a
  device or desktop target.

**Reasons.**
- Failures such as a wrong password, a network error, or a broken database are
  easy to trigger with a fake and hard to trigger reliably with real services.
- The same fakes are reused across tests, so each new screen test is short.
- The flow test catches wiring errors between the router, providers, and
  widgets without needing a device.

**Consequences.**
- Fakes and in-memory repositories are part of the test code and must stay in
  sync with the interfaces.
- The integration test needs a device or a configured desktop toolchain to
  run; `flutter test` alone runs only the tests under `test/`.
