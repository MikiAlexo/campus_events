# Accessibility audit — Campus Events and Clubs

First-pass accessibility checklist for **Milestone 2**. Full TalkBack and 200% text-scale testing on an Android emulator is scheduled before the **Final submission**.

**Device:** Pending Android emulator TalkBack pass (automated widget tests run on Flutter test runner)  
**Screens planned for audit:** Home / Discover Events, Event Details, My Tickets, Organizer Dashboard, Department Schedule Overview  
**Checks:** Semantics labels, focus order, color contrast, minimum touch targets (48x48 dp), text scale 200%, and color not used as the only signal.

| # | Screen | Check | Status (M2) | Notes / Planned Fix | Fixed and checked with TalkBack? |
|---|---|---|---|---|---|
| 1 | Home / Discover Events | Semantics labels & text scale 200% | Pending TalkBack pass | Ensure filter chips and event cards wrap cleanly without overflow at 360 px and 200% text scale | No (scheduled for Final) |
| 2 | Event Details | Touch targets & focus order | Pending TalkBack pass | Verify RSVP, AI Summary, and Map buttons meet 48 dp height and logical focus order | No (scheduled for Final) |
| 3 | My Tickets / Offline Tickets | QR ticket status signal | Pending TalkBack pass | Pair status colors with text/icon labels (`valid`, `checkedIn`) so color is not the only signal | No (scheduled for Final) |
| 4 | Department Schedule | Conflict alert signal | Pending TalkBack pass | Pair red conflict highlight with explicit warning icon and text description | No (scheduled for Final) |

**Problems the automated tests reported:**
- None in `flutter test` (all 17 unit and widget tests pass).

**Problems only TalkBack or the large font showed:**
- Pending manual TalkBack + 200% font-scale pass on Android emulator before Final submission.
