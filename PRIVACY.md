# Privacy policy and data safety — Campus Events and Clubs

Privacy policy and data-safety table completed for **Final** and updated 30 December 2026.

## Privacy policy

1. **Who we are.** *Campus Events and Clubs* is developed by Group 4 (Mikiyas Alemayehu, Yosef Ayele, Nahom Desta, Yonathan Markos). For questions, contact `mikiyasalemayehu81@gmail.com`.
2. **What the app collects.** Your email address and display name when you create an account or sign in, and event listings you publish as an organizer.
3. **Why.** Your email and account ID identify your session and associate your RSVPs/events; event details are displayed to other students for campus event discovery.
4. **Where it is stored, and who can see it.**
   - Account credentials and profile are managed by **Firebase Authentication**.
   - Published event and club listings are stored in **Cloud Firestore** and visible to app users.
   - Your RSVPs, digital QR tickets, and filter/theme preferences are stored **on your phone only** (`drift` SQLite and `shared_preferences`).
   - Academic calendar and room booking schedules are fetched from the **Department Schedule REST API**.
5. **What leaves the phone without being stored.** Search/filter queries sent to Firestore or the REST schedule endpoint; event descriptions sent to the Gemini AI summarizer with user consent and no personal data. Camera frames from the QR ticket scanner are processed on the device only and never leave the phone.
6. **How to delete it.** Users can sign out or clear local app data to remove local tickets/preferences, or request account deletion by emailing `mikiyasalemayehu81@gmail.com`.
7. **Changes.** Updates to this policy will be published in `PRIVACY.md` in the project repository and noted in release notes.

## Data-safety table

| Data | Collected? | Why | Shared with a third party? | Optional for the user? | Encrypted in transit? | Can the user delete it? | Where in the code |
|---|---|---|---|---|---|---|---|
| Email & password | Yes (Firebase Auth) | User authentication and session management | Google Firebase Auth only | Required for account login | Yes (HTTPS/TLS) | Yes (account deletion request) | `lib/features/auth/data/firebase_auth_repository.dart` |
| User display name & role | Yes (Firebase Auth / profile) | Show user profile and role-appropriate UI | Google Firebase Auth only | No | Yes (HTTPS/TLS) | Yes | `lib/features/auth/data/user_mapper.dart` |
| Event listings (title, description, venue, agenda, speaker) | Yes (Cloud Firestore) | Display campus events to students | Google Cloud Firestore only | Organizer-only | Yes (HTTPS/TLS) | Yes (organizer edit/delete) | `lib/features/events/data/firestore_event_repository.dart` |

**Stays on the phone (not collected):**
- Event registrations and digital QR tickets (`lib/features/tickets/data/drift_ticket_repository.dart`, `lib/features/tickets/data/local/app_database.dart`)
- Selected category filter, theme mode, and notification toggle (`lib/core/preferences/preferences_store.dart`)

**Permissions and why each is needed:**

| Permission | Used for | Data it gives the app |
|---|---|---|
| `android.permission.INTERNET` (`AndroidManifest.xml`) | Connecting to Firebase Auth, Cloud Firestore, and the Department Schedule REST API | Network responses (events, schedules, auth tokens) |
| `android.permission.CAMERA` (`AndroidManifest.xml`) | Scanning attendee QR tickets at event check-in. The app asks for camera permission when an organizer opens the QR scanner (`lib/features/organizer/data/mobile_scanner_qr_service.dart`). Manual QR entry stays available when permission is denied, blocked, or restricted. | Camera frames are processed on the device to read QR codes. Frames are not stored, uploaded, or shared. |
| `NSCameraUsageDescription` (`ios/Runner/Info.plist`) | Same camera use as Android, on iOS. The text shown to the user explains that camera frames stay on the device. | Same as Android: camera frames processed on the device only. |
