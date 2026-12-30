# Accessibility audit — Campus Events and Clubs

Accessibility checklist completed for the **Final submission** (30 December 2026).

**Automated checks run with `flutter test test/features/accessibility`:**

- **No overflow at 360 x 800 and 900 x 800 logical pixels:** Home (events and error states), Event Details, My Tickets, Offline Tickets, RSVP Confirmation, QR Ticket Scanner (camera granted and permission blocked), Organizer Dashboard, Department Schedule, Profile & Settings.
- **Text scale 200% at 360 px width:** Home, QR Ticket Scanner (camera granted and permission blocked).
- **Contrast (WCAG 2.1 AA, at least 4.5:1 for normal text):** theme text colors checked in both light and dark themes — `onSurface`, `onSurfaceVariant`, `error`, `primary` on `surface` / `surfaceContainerHighest`; `onError` on `error`; `onErrorContainer` on `errorContainer`; `onPrimaryContainer` on `primaryContainer`.
- **Icon-only buttons:** every `IconButton` on the Home screen has a non-empty tooltip (app bar calendar: `Department Schedule`; search clear: `Clear search`). Department Schedule refresh button has tooltip `Refresh schedule`.
- **QR scanner permission outcomes:** widget tests with a fake service cover granted, denied, permanentlyDenied (with Open Settings prompt), restricted, permission check failure, and manual QR entry fallback.

**Manual device checks:** TalkBack focus order, real camera permission dialogs and the Android "Open Settings" round trip were **not** run on an emulator or device in this environment. Run them before the Final demo.

| # | Screen | Check | Status (Final) | Notes / Fixes | Fixed and checked with TalkBack? |
|---|---|---|---|---|---|
| 1 | Home / Discover Events | Semantics labels, tooltips, text scale 200%, overflow at 360 px and 900 px | Pass (automated) | Clear search icon button now has a tooltip. App bar calendar button has `Department Schedule`. Search text field uses the search keyboard action. Blank search input is trimmed and shows all events; a search with no match shows `No events found. Try another category or search.` Filter chips wrap in a `Wrap`. | No — automated checks only |
| 2 | Event Details | Touch targets, focus order, overflow at 360 px and 900 px | Pass (automated) | Action buttons are at least 48 dp and wrap their labels at 360 px. Hard-coded grey/red text and icons replaced with theme colors (`onSurfaceVariant`, `error`). | No — automated checks only |
| 3 | My Tickets / Offline Tickets | Status not shown by color only; overflow at 360 px and 900 px | Pass (automated) | Status is written as text (`Status: valid`, `Status: checkedIn`) and the status icon has a semantic label (`Valid ticket`, `Checked in`). Grey/red/green colors replaced with theme tokens. | No — automated checks only |
| 4 | RSVP Confirmation | Status signal, overflow at 360 px and 900 px | Pass (automated) | Confirmation and error states use an icon plus text. Red/green colors replaced with `error` and `primary`. | No — automated checks only |
| 5 | QR Ticket Scanner | Permission messages, manual fallback, semantics, overflow at 360 px and 900 px, 200% text | Pass (automated) | Distinct messages and actions for granted (camera preview), denied (`Allow Camera`), permanentlyDenied (`Open Settings` plus a message when settings cannot open), restricted, and permission check failure (`Try Again`). Manual QR entry is always visible. Result text is a live region for screen readers. Empty manual input shows `Enter a ticket QR code to verify.` Permission is re-checked when the app resumes. Camera preview is capped at 280 dp height. | No — camera prompt and TalkBack need a device |
| 6 | Organizer Dashboard | Empty state, contrast, overflow at 360 px and 900 px | Pass (automated) | Grey empty-state text and green status icon replaced with theme tokens. | No — automated checks only |
| 7 | Department Schedule | Conflict alert signal, contrast, overflow at 360 px and 900 px | Pass (automated) | Conflict banner and cards use the warning icon plus text on `errorContainer`/`onErrorContainer`. No-conflict banner uses a check icon plus text on `primaryContainer`/`onPrimaryContainer`. Venue header uses `surfaceContainerHighest`/`onSurface`. Refresh icon button has tooltip `Refresh schedule`. | No — automated checks only |
| 8 | Profile & Settings | Button contrast, overflow at 360 px and 900 px | Pass (automated) | Sign Out button uses `error`/`onError` (white on red failed AA). Error text uses `colorScheme.error`. Theme picker options are text options in a dialog. | No — automated checks only |

**Problems found and fixed:**

- Hard-coded `Colors.grey`, `Colors.black54`, `Colors.red` and `Colors.green` text on light backgrounds failed WCAG AA (grey on white is about 3.0:1; green on white is about 2.8:1) and did not adapt to the dark theme. Replaced with Material 3 theme colors (`onSurfaceVariant`, `error`/`onError`, `primary`, container pairs) in the screens above.
- The clear search `IconButton` had no tooltip. Added `Clear search`.
- A search with only spaces showed the empty message. The query is now trimmed, so a blank search shows all events.
- The QR scanner had no camera permission handling. Added `MobileScannerQrService` (permission_handler) and the camera preview (mobile_scanner), with a distinct message for each permission outcome and manual entry in all states.
- The schedule venue header used a fixed light grey background with theme text, which was unreadable in the dark theme. Changed to theme colors.

**Problems only TalkBack or the large font showed:**

- None in automated tests after the fixes above.
- Still to verify on an Android device or emulator: TalkBack reading order, spoken labels for the camera preview and permission panels, real camera permission dialogs, and returning from Android app settings after allowing the camera.
