# Accessibility audit — Campus Events & Clubs

**Device:** none yet (no Android phone or emulator used for this first pass)
**Screens audited:** planned: Home / Discover (`HomeScreen`) and Event
Details (`EventDetailsScreen`), plus a quick code check of RSVP
Confirmation, My Tickets and Profile.
**Checks:** labels, focus order, contrast, touch targets, text scale
200 %, colour as the only signal.
**Status:** first pass only — a code review, not a TalkBack audit. Nothing
below was checked with TalkBack or on a device. No automated accessibility
guideline tests were run yet.

| # | Screen | Check | What goes wrong | Who is affected | Severity | Fix | Fixed and checked with TalkBack? |
|---|---|---|---|---|---|---|---|
| 1 | Home | Labels | Search `TextField` has only a hint ("Search events...") and a clear icon button with no tooltip or semantic label. A screen reader reads the hint at best, and the clear button has no name. | Screen reader users | Makes use harder | Add `labelText: 'Search events'` and `tooltip: 'Clear search'` (already on other icons). | Not fixed, not checked with TalkBack |
| 2 | Home | Labels / colour | Category `FilterChip`s show selected state with colour and a check mark, and each chip has a text label (Tech, Social, Career, Arts, Sports, All). Code review: pass. | — | — | No change needed from reading; confirm with TalkBack. | Not checked with TalkBack |
| 3 | Home | Touch targets | Event cards are `ListTile`s with `onTap`; the whole row is at least 48 dp high. Code review: pass. | — | — | Confirm on device. | Not checked with TalkBack |
| 4 | Event Details | Text scale 200 % | "RSVP for Event" and "View AI Event Summary" sit side by side in a `Row` with two `Expanded` buttons. At 200 % text scale the labels will wrap to several lines or clip inside the buttons. | Users with large fonts | Makes use harder | Stack the buttons in a `Wrap` or `Column` at large text scale. | Not fixed, not checked with TalkBack |
| 5 | Event Details | Labels / focus order | Rows use an icon plus "Date", "Venue", "Club", "Agenda", "Speaker" labels; text is in reading order. Icons are decorative and have no labels. Code review: mostly pass; order not checked with TalkBack. | Screen reader users | Minor | Mark decorative icons `ExcludeSemantics` if double reading is heard. | Not fixed, not checked with TalkBack |
| 6 | Event Details | Contrast | Error state uses `Colors.red` icon on the default surface. Success/status icons use `Colors.green` in My Tickets and QR Scanner. These fixed colours may fail contrast in dark theme. | Low-vision users | Minor | Use `colorScheme.error` / theme colours and run `textContrastGuideline`. | Not fixed, not checked with TalkBack |
| 7 | RSVP Confirmation / My Tickets | Labels / colour | Ticket status is shown with text ("Status: confirmed", "Status: checkedIn") and an icon, so colour is not the only signal. Loading, error and empty states all have text. Code review: pass. | — | — | Confirm with TalkBack. | Not checked with TalkBack |
| 8 | Profile | Labels | Theme setting opens a dialog with icon plus text options (System / Light / Dark). Notifications is a `SwitchListTile` with a text title. Code review: pass. | — | — | Confirm on device. | Not checked with TalkBack |
| 9 | My Tickets / Offline Tickets / QR Scanner | Text scale 200 % | Not checked. Lists use `ListTile` with two-line subtitles; long QR strings may wrap or clip at 200 %. | Users with large fonts | Unknown until checked | Check on device or with a `TextScaler.linear(2)` widget test. | Not checked with TalkBack |

Severity: **blocks use** (the user cannot finish the task), **makes use
harder** (the user can finish, with effort or a guess), **minor**
(the user notices, but it does not slow them down).

**Problems the automated tests reported:** none yet — no
`meetsGuideline` widget tests are written for our screens in this pass.

**Problems only TalkBack or the large font showed:** not checked yet;
this needs an Android device or emulator with TalkBack.

**Next steps for the group**

1. Run both screens on a device with TalkBack and fill in the last column.
2. Add a widget test with `textContrastGuideline`, `androidTapTargetGuideline`,
   `labeledTapTargetGuideline` and `TextScaler.linear(2)` for the two screens.
3. Fix rows 1, 4 and 6, then check them again.
