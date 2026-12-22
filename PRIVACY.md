# Privacy policy and data safety — Campus Events & Clubs

First pass, 2026-12-22 (branch `feature/m2-local-persistence-tests`).
Every row below comes from the code on this branch.

## Privacy policy

1. **Who we are.** Campus Events & Clubs is a student project for the
   Mobile Application Development course. The team is Mikiyas Alemayehu,
   Yosef Ayele, Nahom Desta and Yonathan Markos. Questions:
   `abebe.kebede@university.edu` is a placeholder demo account; the group
   must add a real contact email before release.
2. **What the app collects.** Your email address and password (sign-in);
   your full name, email address, programme, role and the date you created
   the account (profile); event details that organizers save (title,
   description, category, start and end time, agenda, speaker name and
   bio, image URL, participant limit, organizer id, club id, venue id);
   your RSVP and ticket records (event id, user id, ticket id, QR code,
   times, status).
3. **Why.** Sign-in data creates and protects your account. Profile data
   tells organizers and the app who you are and which role you have. Event
   data shows events to students. RSVP and ticket data gives you a ticket
   for an event and lets organizers check you in at the door.
4. **Where it is stored, and who can see it.**
   - Sign-in data is held by Firebase Authentication (Google).
   - Profile data is in Cloud Firestore `users/{uid}`. Event and club data
     is in Cloud Firestore `events` and `clubs`.
   - RSVP and ticket data stays on your phone in a local SQLite database.
   - App settings (theme, notifications switch, home category filter) stay
     on your phone in `shared_preferences`.
   - **Gap:** Firestore security rules are not in the repo yet, so who can
     read or write `users`, `events` and `clubs` is not fixed in code.
5. **What leaves the phone without being stored by us.** The Department
   Schedule screen sends the venue id to the REST schedule service
   (`GET /api/bookings?venueId=...`) and reads
   `GET /api/bookings/conflicts`. No personal data is in these requests.
   The AI Event Summary screen shows fixed sample text and sends nothing.
6. **How to delete it.** Clearing app data or uninstalling deletes the
   local database and settings. **Gap:** the app has no button to delete
   the account or the Firestore `users` document. The group must add one
   or give an email address for deletion requests.
7. **Changes.** A new version of this policy will be committed to the
   repository with the code change that causes it. The group must tell
   testers where to read it.

## Data-safety table

"Collected" means the data leaves the phone.

| Data | Collected? | Why | Shared with a third party? | Optional for the user? | Encrypted in transit? | Can the user delete it? | Where in the code |
|---|---|---|---|---|---|---|---|
| Email address and password | Yes | Create and sign in to the account | Yes — Firebase Authentication (Google) | No: needed for an account | Yes (Firebase SDK, HTTPS) | No in-app account deletion yet (gap); delete via Firebase console | `lib/features/auth/data/auth_gateway.dart` (`createUserWithEmailAndPassword`, `signInWithEmailAndPassword`) |
| Full name, email, programme, role, account creation date | Yes | Show the profile and give the right role (student, organizer, coordinator) | Yes — Cloud Firestore (Google) | No: stored when the account is created | Yes (Firestore SDK, HTTPS) | No in-app deletion yet (gap) | `lib/features/auth/data/user_mapper.dart` (`userToFirestore`), `lib/features/auth/data/auth_gateway.dart` (`saveUser` → `users/{uid}`) |
| Organizer event fields: title, description, category, start/end time, agenda, speaker name and bio, image URL, participant limit, organizer id, club id, venue id | Yes | Publish and edit events for students | Yes — Cloud Firestore (Google); readable by signed-in app users once rules allow | Yes: only organizers create events | Yes (Firestore SDK, HTTPS) | No delete button; organizers can edit. Gap: no delete. | `lib/features/events/data/firestore_event_mapper.dart` (`eventToFirestore`), `lib/features/events/data/firestore_event_repository.dart` (`createEvent`, `updateEvent`) |
| Club fields: id, name, description, organizer id | No (read only) | Show the club name on event details | Read from Cloud Firestore (Google); the app does not write clubs | — | Yes (Firestore SDK, HTTPS) | — | `lib/features/events/data/firestore_event_repository.dart` (`watchClubs`, `fetchClubs`) |
| Venue id sent to the schedule service | Yes (request only) | Show bookings and venue conflicts for the coordinator | Yes — the group's Express schedule API (`SCHEDULE_API_BASE_URL`) | Yes: only the coordinator screen calls it | No in development: default URL is `http://localhost:3000` (gap: production must use HTTPS) | — | `lib/features/coordinator/data/rest_schedule_repository.dart` (`getEventsForVenue`, `findVenueConflicts`) |

**Stays on the phone (not collected):**

- Drift SQLite database `campus_events.sqlite`:
  - `registrations`: id, userId, eventId, registeredAt, status
  - `tickets`: id, registrationId, qrCodeValue, issuedAt, status, checkedInAt
  - Code: `lib/features/tickets/data/local/app_database.dart`,
    `lib/features/tickets/data/drift_ticket_repository.dart`.
  - Deleted when the user clears app data or uninstalls the app. It is
    not encrypted by the app (it relies on the phone's storage encryption).
- `shared_preferences`:
  - `home_event_category` (selected Home category filter)
  - `settings_theme_mode` (system / light / dark)
  - `settings_notifications_enabled` (notification switch; **gap:** the
    app stores this value but does not send notifications yet)
  - Code: `lib/features/events/presentation/event_providers.dart`,
    `lib/features/profile/presentation/settings_providers.dart`,
    `lib/main.dart`.

**Permissions and why each is needed:**

`android/app/src/main/AndroidManifest.xml` declares no
`<uses-permission>` entries.

| Permission (from `AndroidManifest.xml`) | Used for | Data it gives the app |
|---|---|---|
| None declared by the app | — | — |
| `INTERNET` (added by the merged manifest of Firebase / http plugins) | Sign-in, Firestore, schedule API | Network access only |
| Camera, location, storage, notifications | Not requested | QR check-in is typed by hand; map uses fixed campus data |

**Known gaps (do not leave out of the table):**

1. No in-app account or data deletion.
2. Firestore security rules are not in the repo yet.
3. The REST schedule URL is HTTP in development; production must use HTTPS.
4. The notification switch saves a value, but the app does not send
   notifications yet.
5. `android/app/google-services.json` is committed.
