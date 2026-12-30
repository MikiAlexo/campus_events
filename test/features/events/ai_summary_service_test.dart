import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/data/gemini_ai_summary_service.dart';
import 'package:campus_events_clubs/features/events/domain/ai_summary_service.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/presentation/ai_event_summary_screen.dart';
import 'package:campus_events_clubs/features/events/presentation/ai_summary_providers.dart';

import 'fake_event_repository.dart';

Event _sampleEvent() {
  return Event(
    id: 'event-ai-1',
    title: 'Flutter Architecture Workshop',
    description:
        'Learn Riverpod, Freezed, and testing patterns for scalable apps.',
    category: EventCategory.tech,
    startDateTime: DateTime(2026, 12, 10, 9, 0),
    endDateTime: DateTime(2026, 12, 10, 12, 0),
    agenda: '09:00 Riverpod\n10:30 Freezed\n11:15 Testing',
    speakerName: 'Meron Tadesse',
    speakerBio: 'Senior Flutter engineer',
    imageUrl: 'https://example.com/banner.png',
    participantLimit: 60,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: 'venue-2',
  );
}

class FakeAiSummaryService implements AiSummaryService {
  FakeAiSummaryService({
    this.result,
    this.error,
    this.delay = Duration.zero,
  });

  final AiSummaryResult? result;
  final Object? error;
  final Duration delay;

  int callCount = 0;

  @override
  Future<AiSummaryResult> summarizeEvent({
    required Event event,
    required List<String> userInterests,
  }) async {
    callCount++;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (error != null) {
      throw error!;
    }
    return result ??
        const AiSummaryResult(
          takeaways: <String>[
            'Covers Riverpod state management basics',
            'Demonstrates Freezed immutable models',
            'Includes practical testing patterns',
          ],
          relevanceTags: <String>['Flutter', 'Architecture'],
          disclaimer: GeminiAiSummaryService.defaultDisclaimer,
        );
  }
}

void main() {
  group('GeminiAiSummaryService', () {
    test('returns parsed takeaways, tags, and disclaimer on success', () async {
      String? capturedPrompt;
      final GeminiAiSummaryService service = GeminiAiSummaryService(
        apiKey: 'test-key-not-real',
        textGenerator: (String prompt) async {
          capturedPrompt = prompt;
          return '''
{
  "takeaways": [
    "Covers Riverpod providers",
    "Uses Freezed models",
    "Demonstrates unit testing"
  ],
  "relevanceTags": ["Flutter", "Dart", "Testing"]
}
''';
        },
      );

      final AiSummaryResult result = await service.summarizeEvent(
        event: _sampleEvent(),
        userInterests: const <String>['mobile', 'tech'],
      );

      expect(result.takeaways.length, equals(3));
      expect(result.relevanceTags, containsAll(<String>['Flutter', 'Dart']));
      expect(result.disclaimer, contains('verify'));
      expect(capturedPrompt, contains('Flutter Architecture Workshop'));
      expect(capturedPrompt, contains('mobile, tech'));
      expect(capturedPrompt, isNot(contains('user-organizer-1')));
      expect(capturedPrompt, isNot(contains('@')));
    });

    test('strips markdown code fences before parsing JSON', () async {
      final GeminiAiSummaryService service = GeminiAiSummaryService(
        apiKey: 'test-key-not-real',
        textGenerator: (String _) async => '''
```json
{"takeaways": ["One"], "relevanceTags": ["Flutter"]}
```
''',
      );

      final AiSummaryResult result = await service.summarizeEvent(
        event: _sampleEvent(),
        userInterests: const <String>[],
      );

      expect(result.takeaways, equals(const <String>['One']));
      expect(result.relevanceTags, equals(const <String>['Flutter']));
    });

    test('throws NetworkException when API key is missing', () async {
      final GeminiAiSummaryService service = GeminiAiSummaryService(
        apiKey: '',
      );

      await expectLater(
        () => service.summarizeEvent(
          event: _sampleEvent(),
          userInterests: const <String>['tech'],
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws NetworkException on timeout (slow response)', () async {
      final GeminiAiSummaryService service = GeminiAiSummaryService(
        apiKey: 'test-key-not-real',
        timeout: const Duration(milliseconds: 20),
        textGenerator: (String _) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return '{"takeaways": ["Too late"], "relevanceTags": []}';
        },
      );

      await expectLater(
        () => service.summarizeEvent(
          event: _sampleEvent(),
          userInterests: const <String>['tech'],
        ),
        throwsA(
          isA<NetworkException>().having(
            (NetworkException e) => e.message,
            'message',
            contains('too long'),
          ),
        ),
      );
    });

    test('throws NetworkException on malformed JSON response', () async {
      final GeminiAiSummaryService service = GeminiAiSummaryService(
        apiKey: 'test-key-not-real',
        textGenerator: (String _) async => 'Not JSON at all',
      );

      await expectLater(
        () => service.summarizeEvent(
          event: _sampleEvent(),
          userInterests: const <String>['tech'],
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws NetworkException when takeaways list is empty', () async {
      final GeminiAiSummaryService service = GeminiAiSummaryService(
        apiKey: 'test-key-not-real',
        textGenerator: (String _) async =>
            '{"takeaways": [], "relevanceTags": ["Flutter"]}',
      );

      await expectLater(
        () => service.summarizeEvent(
          event: _sampleEvent(),
          userInterests: const <String>['tech'],
        ),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('AiSummaryController', () {
    test('consent refused never calls the AI service', () async {
      final FakeAiSummaryService fakeService = FakeAiSummaryService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          aiSummaryServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      expect(
        container.read(aiSummaryControllerProvider).status,
        equals(AiSummaryStatus.awaitingConsent),
      );

      container.read(aiSummaryControllerProvider.notifier).declineConsent();

      expect(
        container.read(aiSummaryControllerProvider).status,
        equals(AiSummaryStatus.refused),
      );
      expect(fakeService.callCount, equals(0));
    });

    test('moves from loading to success after consent', () async {
      final FakeAiSummaryService fakeService = FakeAiSummaryService();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          aiSummaryServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(aiSummaryControllerProvider.notifier)
          .consentAndSummarize(
            event: _sampleEvent(),
            userInterests: const <String>['tech'],
          );

      final AiSummaryState state = container.read(aiSummaryControllerProvider);
      expect(state.status, equals(AiSummaryStatus.success));
      expect(state.result?.takeaways.length, equals(3));
      expect(fakeService.callCount, equals(1));
    });

    test('moves to error state when service throws NetworkException', () async {
      final FakeAiSummaryService fakeService = FakeAiSummaryService(
        error: const NetworkException('Request timed out'),
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          aiSummaryServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(aiSummaryControllerProvider.notifier)
          .consentAndSummarize(
            event: _sampleEvent(),
            userInterests: const <String>['tech'],
          );

      final AiSummaryState state = container.read(aiSummaryControllerProvider);
      expect(state.status, equals(AiSummaryStatus.error));
      expect(state.errorMessage, equals('Request timed out'));
    });
  });

  group('AiEventSummaryScreen widget tests', () {
    testWidgets('shows disclosure first and does not send when declined', (
      WidgetTester tester,
    ) async {
      final Event event = _sampleEvent();
      final FakeEventRepository eventRepo = FakeEventRepository(
        events: <Event>[event],
      );
      final FakeAiSummaryService fakeAi = FakeAiSummaryService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            eventRepositoryProvider.overrideWithValue(eventRepo),
            aiSummaryServiceProvider.overrideWithValue(fakeAi),
          ],
          child: MaterialApp(
            home: AiEventSummaryScreen(eventId: event.id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Before we generate your summary'), findsOneWidget);
      expect(find.text('Agree & Generate Summary'), findsOneWidget);

      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();

      expect(find.text('AI summary declined'), findsOneWidget);
      expect(fakeAi.callCount, equals(0));
    });

    testWidgets('shows loading then takeaways with disclaimer after consent', (
      WidgetTester tester,
    ) async {
      final Event event = _sampleEvent();
      final FakeEventRepository eventRepo = FakeEventRepository(
        events: <Event>[event],
      );
      final FakeAiSummaryService fakeAi = FakeAiSummaryService(
        delay: const Duration(milliseconds: 50),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            eventRepositoryProvider.overrideWithValue(eventRepo),
            aiSummaryServiceProvider.overrideWithValue(fakeAi),
          ],
          child: MaterialApp(
            home: AiEventSummaryScreen(eventId: event.id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Agree & Generate Summary'));
      await tester.pump();
      expect(find.text('Generating summary...'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('AI-Generated Takeaways:'), findsOneWidget);
      expect(
        find.text('Covers Riverpod state management basics'),
        findsOneWidget,
      );
      expect(
        find.textContaining('verify dates, venue, and requirements'),
        findsOneWidget,
      );
      expect(fakeAi.callCount, equals(1));
    });
  });
}
