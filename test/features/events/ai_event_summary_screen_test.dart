import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/domain/ai_summary_service.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/presentation/ai_event_summary_screen.dart';
import 'package:campus_events_clubs/features/events/presentation/ai_summary_providers.dart';

import 'fake_event_repository.dart';

class _FakeAiSummaryService implements AiSummaryService {
  _FakeAiSummaryService({this.error});

  final Object? error;
  int calls = 0;

  @override
  Future<AiSummaryResult> summarizeEvent({
    required Event event,
    required List<String> userInterests,
  }) async {
    calls++;
    if (error != null) {
      throw error!;
    }
    return const AiSummaryResult(
      takeaways: <String>[
        'Practical Flutter patterns',
        'Widget testing basics',
      ],
      relevanceTags: <String>['Flutter', 'UI/UX'],
      disclaimer: 'AI summary. Check the event details before you go.',
    );
  }
}

Event _event() {
  return Event(
    id: 'event-1',
    title: 'Flutter and Dart Workshop',
    description: 'Hands-on Flutter workshop.',
    category: EventCategory.tech,
    startDateTime: DateTime(2026, 12, 5, 9),
    endDateTime: DateTime(2026, 12, 5, 12),
    agenda: 'Agenda',
    speakerName: 'Meron Tadesse',
    speakerBio: 'Speaker bio',
    imageUrl: 'https://example.com/image.png',
    participantLimit: 60,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: 'venue-2',
  );
}

Widget _app({
  required FakeEventRepository events,
  required AiSummaryService ai,
  String eventId = 'event-1',
}) {
  return ProviderScope(
    overrides: [
      eventRepositoryProvider.overrideWithValue(events),
      aiSummaryServiceProvider.overrideWithValue(ai),
    ],
    child: MaterialApp(home: AiEventSummaryScreen(eventId: eventId)),
  );
}

void main() {
  late FakeEventRepository events;

  setUp(() {
    events = FakeEventRepository(events: [_event()]);
  });

  tearDown(() async {
    await events.dispose();
  });

  testWidgets('shows consent first, then takeaways and relevance tags',
      (tester) async {
    final _FakeAiSummaryService ai = _FakeAiSummaryService();

    await tester.pumpWidget(_app(events: events, ai: ai));
    await tester.pumpAndSettle();

    expect(find.text('AI Event Summary'), findsOneWidget);
    expect(find.text('Before we generate your summary'), findsOneWidget);
    expect(ai.calls, equals(0));

    await tester.tap(find.text('Agree & Generate Summary'));
    await tester.pumpAndSettle();

    expect(find.text('AI-Generated Takeaways:'), findsOneWidget);
    expect(find.text('Practical Flutter patterns'), findsOneWidget);
    expect(find.text('Topical Relevance:'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'Flutter'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'UI/UX'), findsOneWidget);
    expect(ai.calls, equals(1));
  });

  testWidgets('shows the AI error message when the summary fails',
      (tester) async {
    final _FakeAiSummaryService ai = _FakeAiSummaryService(
      error: const NetworkException('Request timed out'),
    );

    await tester.pumpWidget(_app(events: events, ai: ai));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agree & Generate Summary'));
    await tester.pumpAndSettle();

    expect(find.text('Summary unavailable'), findsOneWidget);
    expect(find.text('Request timed out'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows error state when the event fails to load',
      (tester) async {
    events.fetchEventError = const StorageException(
      'Could not load the event.',
    );
    final _FakeAiSummaryService ai = _FakeAiSummaryService();

    await tester.pumpWidget(_app(events: events, ai: ai));
    await tester.pumpAndSettle();

    expect(find.text('Could not load event'), findsOneWidget);
    expect(find.text('Could not load the event.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows empty state when the event is not found',
      (tester) async {
    final _FakeAiSummaryService ai = _FakeAiSummaryService();

    await tester.pumpWidget(
      _app(events: events, ai: ai, eventId: 'missing'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Event not found'), findsOneWidget);
  });
}
