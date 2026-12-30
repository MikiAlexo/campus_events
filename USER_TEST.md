# User Testing — Campus Events and Clubs

The Final task asks for a real person outside the group to try the app. This
file has two parts:

1. The **test session script** the team uses to run the session.
2. The **session record** that must be filled with the real tester, the three
   observed tasks, the two problems found, and the changes made.

> **Status:** The session with an external tester has **not been run yet**.
> The "Session record" section below contains placeholders only. Do not
> invent a tester name or results. Fill it in after the real session.

---

## 1. How to run the session

**Who:** one person outside the group who has not used the app before. A
student from another programme is a good choice, because they are close to
the main user group.

**Build to test:** run the app with the demo data so the session does not need
a live Firebase project or the Express server:

```bash
flutter run --dart-define=APP_FLAVOR=development
```

If the tester uses a build without Firebase, sign in with the demo student
account:

- Email: `abebe.kebede@university.edu`
- Password: `password123`

**Rules for the team:**
- Give the tester the phone and the three tasks below. Do not help unless the
  tester is completely stuck. Write down where the tester gets stuck.
- Ask the tester to think out loud.
- Do not explain the UI before the tester tries it.
- Record only what the tester did and said. No private data.

**The three tasks:**
1. Find the "Flutter and Dart Workshop" event and open its details.
2. RSVP for that event and show the ticket QR code.
3. Find the saved ticket on the offline tickets screen.

**Questions after the tasks:**
- What was easy? What was confusing?
- Was any message unclear (empty list, no network, camera permission)?
- Could you read all text on the screen?

---

## 2. Session record

Fill every field after the session. Keep the same headings.

### Who tried the app

| Field | Value |
|---|---|
| Tester name or initials | _TBD — fill after the session_ |
| Relation to the group | _TBD — must be outside the group_ |
| Programme / year | _TBD_ |
| Date and place | _TBD_ |
| Device and OS version | _TBD_ |
| App build (commit / branch) | _TBD_ |

### Three things the tester did

| # | Task | What the tester did | Result (done / partly / failed) | Notes |
|---|---|---|---|---|
| 1 | Find and open an event | _TBD_ | _TBD_ | _TBD_ |
| 2 | RSVP and show the QR ticket | _TBD_ | _TBD_ | _TBD_ |
| 3 | Open the offline tickets screen | _TBD_ | _TBD_ | _TBD_ |

### Two problems found

| # | Problem | Where it happened | How serious (blocker / major / minor) |
|---|---|---|---|
| 1 | _TBD_ | _TBD_ | _TBD_ |
| 2 | _TBD_ | _TBD_ | _TBD_ |

### What we changed

For each problem, write the change and the test that checks it. If a problem
is not fixed yet, say so and say why.

| # | Problem | Change made | Files touched | Test added or updated | Status |
|---|---|---|---|---|---|
| 1 | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |
| 2 | _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

### Tester's closing comments

_TBD — write the tester's own words, short and unchanged._
