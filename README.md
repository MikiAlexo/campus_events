# Campus Events and Clubs

An app that helps university students with discovering college activities so that they can engage with campus communities.

## Features

- **Discover & Filter Events:** Browse upcoming campus events, filter by category (`tech`, `social`, `career`, `arts`, `sports`), and search by keyword (backed by Cloud Firestore).
- **Authentication & Roles:** Email/password sign-in, registration, and profile management via Firebase Auth.
- **RSVP & Offline Digital Tickets:** Register for events and view QR-code tickets persisted locally with `drift` (SQLite) so tickets survive app restarts and work offline.
- **Camera QR Check-In:** Organizers scan attendee QR tickets using `mobile_scanner` with full camera permission outcome handling (`granted`, `denied`, `permanentlyDenied`, `restricted`) and manual entry fallback.
- **AI Event Summary:** Generates concise takeaways and topical relevance tags via Google Gemini (`google_generative_ai`) behind `AiSummaryService`, with explicit user consent, disclosure, and slow/refused/error handling.
- **Department Schedule Overview:** Fetches academic calendar and room bookings from the Node.js/Express REST API (`server/`) and highlights overlapping venue conflicts.
- **User Preferences & Accessibility:** Persists filters/theme with `shared_preferences`; verified at 360 px and 900 px widths, WCAG AA contrast, and semantic labels.

## Screenshots

| Home / Discover | Event Details | My Tickets | Organizer Dashboard |
|---|---|---|---|
| ![Home](image.png) | ![Details](image-1.png) | ![Tickets](image-2.png) | ![Organizer](image-3.png) |

## Architecture

Feature-first clean architecture with Riverpod state management and immutable `freezed` models:

```mermaid
flowchart LR
  UI["Presentation (14 Screens + Riverpod)"] --> Domain["Domain (freezed Models + Repository & Service Interfaces)"]
  Domain --> Local["Local (Drift SQLite + SharedPreferences)"]
  Domain --> Rest["REST API (server/ Express)"]
  Domain --> Firebase["Firebase (Auth + Cloud Firestore)"]
  Domain --> DeviceAI["Device & AI (MobileScanner + Gemini API)"]
```

- `lib/core/` — theme, `go_router`, `AppConfig` flavours, `AppException` error types, `SharedPreferences` store, and Riverpod providers.
- `lib/features/<feature>/{domain,data,presentation}/` — `auth`, `events`, `tickets`, `organizer`, `coordinator`, `map`, and `profile`.
- `server/` — Node.js/Express REST API for academic calendar and venue booking schedules.
- `firestore.rules` & `firestore_rules/` — Cloud Firestore security rules and unit tests.

## Setup Instructions

### Prerequisites
- **Flutter:** `3.47.7` (Dart `>=3.13.5 <4.0.0`)
- **Node.js:** `18+` or `22+` (for `server/` and Firestore rules tests)

### 1. Clone and install Flutter dependencies
```bash
git clone https://github.com/MikiAlexo/campus_events.git
cd campus_events
flutter pub get
```

### 2. (Optional) Regenerate `freezed` and `drift` code
Generated `*.freezed.dart` and `*.g.dart` files are committed to the repository. If you modify a `@freezed` model or `drift` table, run:
```bash
dart run build_runner build
```

### 3. Start the Department Schedule REST API (`server/`)
```bash
cd server
npm install
npm start
```
The server runs at `http://localhost:3000` (`/api/health`, `/api/calendar`, `/api/bookings`, `/api/bookings/conflicts`).

### 4. Run the app (Flavours)
- **Development flavour** (Android Emulator + local REST server):
  ```bash
  flutter run --flavor development --dart-define=APP_FLAVOR=development --dart-define=SCHEDULE_API_BASE_URL=http://10.0.2.2:3000
  ```
- **Production flavour** (with Gemini API key passed at build/run time):
  ```bash
  flutter run --flavor production --dart-define=APP_FLAVOR=production --dart-define=GEMINI_API_KEY=<your-key>
  ```

### 5. Run static analysis, tests, and CI
```bash
flutter analyze --fatal-infos lib test integration_test
flutter test --coverage
flutter test integration_test/app_test.dart
```
GitHub Actions CI (`.github/workflows/ci.yml`) runs `flutter pub get`, `flutter analyze --fatal-infos lib test`, and `flutter test --coverage` on every push, PR, and tag.
