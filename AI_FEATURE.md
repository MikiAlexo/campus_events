# AI Feature — Event Agenda Summarizer

## Overview
The **AI Event Summary** feature (User Story 7) generates concise key takeaways and topical relevance tags for a campus event using the **Google Gemini API** (`google_generative_ai`). It is strictly **opt-in** and **advisory**: the app never sends data without explicit user consent and never auto-RSVPs, edits events, or makes decisions on the user's behalf.

## Key Files
- Domain contract: `lib/features/events/domain/ai_summary_service.dart` (`AiSummaryService`, `AiSummaryResult`)
- Implementation: `lib/features/events/data/gemini_ai_summary_service.dart` (`GeminiAiSummaryService`)
- Riverpod state: `lib/features/events/presentation/ai_summary_providers.dart` (`AiSummaryController`, `AiSummaryState`, `AiSummaryStatus`)
- UI screen: `lib/features/events/presentation/ai_event_summary_screen.dart` (`AiEventSummaryScreen`)
- Tests: `test/features/events/ai_summary_service_test.dart`

## Data Flow
```text
Event details (title, description, agenda, category)
  + non-PII topical interest tags
        │
        ▼
Disclosure & Consent Card (AiEventSummaryScreen)
  ├── User taps "Decline" ──────────► State: refused (nothing sent)
  └── User taps "Agree & Generate" ─► State: loading
                                            │
                                            ▼ (HTTPS, 15s timeout)
                                    Google Gemini API
                                    (gemini-1.5-flash)
                                            │
                                            ▼
                                JSON parsed & validated
                                            │
                          ┌─────────────────┴─────────────────┐
                          ▼                                   ▼
                 State: success                      State: error
          (takeaways + tags + disclaimer)     (retry / cancel, no crash)
```

## Privacy & Consent
- **What IS sent:** `event.title`, `event.category.name`, `event.description`, `event.agenda`, and non-PII topical tags (currently the event's category).
- **What is NOT sent:** No user name, email address, student ID, Firebase UID, or organizer ID is ever included in the prompt (`GeminiAiSummaryService.buildPrompt`).
- **Explicit consent:** Opening `AiEventSummaryScreen` always shows the disclosure card first (`awaitingConsent`). No network call happens until the user taps **Agree & Generate Summary**.
- **Refusal path:** Tapping **Decline** switches to the `refused` state, confirms no data was sent, and lets the user keep reading the full original event description.

## Failure Modes Handled
| Scenario | Behavior |
|---|---|
| Missing `GEMINI_API_KEY` | Throws `NetworkException` explaining `--dart-define=GEMINI_API_KEY=...` |
| Slow / unreachable network | Times out after 15 s and throws `NetworkException` with Retry button |
| Refused consent | Never calls `AiSummaryService`; shows declined notice |
| Empty or malformed JSON | Throws `NetworkException`; shows error card without crashing |
| Gemini SDK error | Caught and mapped to `NetworkException` |

## Limitations & Safety
- AI summaries may omit or misstate details, so the **original event description stays visible above the summary** and a yellow disclaimer banner tells users to verify dates, venue, and requirements.
- API keys are injected at build/run time via `--dart-define=GEMINI_API_KEY=<key>` and are **never hardcoded** or committed to the repository.
- Output is purely informational — the app performs **no automatic actions** based on AI output.

## Running & Testing
- Run with Gemini enabled:
  ```bash
  flutter run --dart-define=GEMINI_API_KEY=<your-key>
  ```
- Unit & widget tests mock the service (`FakeAiSummaryService` and injectable `AiTextGenerator`), so `flutter test` runs offline without an API key:
  ```bash
  flutter test test/features/events/ai_summary_service_test.dart
  ```
