# Campus Events and Clubs

An app that helps university students with discovering college activities so that they can engage with campus communities.

## Features (Milestone 2)

- **Discover & Filter Events:** Browse upcoming campus events, filter by category (`tech`, `social`, `career`, `arts`, `sports`), and search by keyword (backed by Cloud Firestore).
- **Authentication & Roles:** Email/password sign-in, registration, and profile management via Firebase Auth.
- **RSVP & Offline Digital Tickets:** Register for events and view QR-code tickets persisted locally with `drift` (SQLite) so tickets survive app restarts and work offline.
- **User Preferences:** Last-selected category filter and theme/notification preferences persisted with `shared_preferences`.
- **Organizer Tools:** Create and edit events, view organizer dashboard, and verify sample tickets via the QR scanner screen.
- **Department Schedule Overview:** Fetch academic calendar and room bookings from the custom Node.js/Express REST API (`server/`) and highlight overlapping venue conflicts.

## Architecture

Feature-first clean architecture with Riverpod state management and immutable `freezed` models:

- `lib/core/` — theme, `go_router` configuration, shared widgets, `AppException` error types, `SharedPreferences` store, and Riverpod repository providers.
- `lib/features/<feature>/{domain,data,presentation}/` — `auth`, `events`, `tickets`, `organizer`, `coordinator`, `map`, and `profile`.
- `server/` — Node.js/Express REST API for academic calendar and venue booking schedules.

## Setup Instructions

### Prerequisites
- **Flutter:** `3.47.7` (or compatible `3.47.x` with Dart `>=3.13.5 <4.0.0`)
- **Node.js:** `18+` or `22+` (for the Department Schedule REST API)

### 1. Clone and install Flutter dependencies
```bash
git clone https://github.com/MikiAlexo/Mobile-Project.git
cd "Mobile project"
flutter pub get
```

### 2. (Optional) Regenerate `freezed` and `drift` code
Generated `*.freezed.dart` and `*.g.dart` files are committed to the repository. If you modify a `@freezed` model or `drift` table, run:
```bash
dart run build_runner build
```

### 3. Start the Department Schedule REST API (`server/`)
Install dependencies (Node.js 18+ / 22+):
```bash
cd server
npm install
```

Start the Express server:
```bash
npm start
```
The server runs at `http://localhost:3000`.

Endpoints:
- `GET /api/health` — health check
- `GET /api/calendar` — academic calendar JSON
- `GET /api/bookings` — room bookings JSON (supports `?venueId=venue-2`)
- `GET /api/bookings/conflicts` — overlapping venue booking conflicts JSON

### 4. Run the Flutter app
- **Desktop / Web / iOS Simulator** (uses `http://localhost:3000` by default):
  ```bash
  flutter run -d chrome
  ```
- **Android Emulator** (pass the emulator host alias):
  ```bash
  flutter run --dart-define=SCHEDULE_API_BASE_URL=http://10.0.2.2:3000
  ```

### 5. Run static analysis and tests
```bash
flutter analyze --fatal-infos
flutter test --coverage
```
