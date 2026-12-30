import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/presentation/event_details_screen.dart';
import 'package:campus_events_clubs/features/events/presentation/home_screen.dart';
import 'package:campus_events_clubs/features/organizer/presentation/create_edit_event_screen.dart';

import '../../helpers/fake_preferences_store.dart';
import 'fake_event_repository.dart';

Widget _app(ProviderContainer container, Widget home) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(home: home),
  );
}

Event _event({
  String id = 'event-1',
  String title = 'Flutter and Dart Workshop',
  String description = 'Hands-on Flutter workshop.',
  EventCategory category = EventCategory.tech,
}) {
  return Event(
    id: id,
    title: title,
    description: description,
    category: category,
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

FakeEventRepository _seededEvents() {
  return FakeEventRepository(
    events: [
      _event(),
      _event(
        id: 'event-2',
        title: 'Career Fair 2026',
        description: 'Meet recruiters from many companies.',
        category: EventCategory.career,
      ),
    ],
  );
}

void main() {
  late FakeEventRepository fakeEvents;
  late ProviderContainer container;

  setUp(() {
    fakeEvents = FakeEventRepository();
    container = ProviderContainer(
      overrides: [
        eventRepositoryProvider.overrideWithValue(fakeEvents),
        preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await fakeEvents.dispose();
  });

  group('HomeScreen states', () {
    testWidgets('shows loading state while events load', (tester) async {
      fakeEvents.deferWatchEvents = true;

      await tester.pumpWidget(_app(container, const HomeScreen()));
      await tester.pump();

      expect(find.text('Loading events...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows error state with retry on failure', (tester) async {
      fakeEvents.watchEventsError = const StorageException(
        'Could not load events.',
      );

      await tester.pumpWidget(_app(container, const HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Could not load events'), findsOneWidget);
      expect(find.text('Could not load events.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      fakeEvents.watchEventsError = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No events found. Try another category or search.'),
          findsOneWidget);
    });

    testWidgets('shows empty state when there are no events', (tester) async {
      await tester.pumpWidget(_app(container, const HomeScreen()));
      await tester.pumpAndSettle();

      expect(
        find.text('No events found. Try another category or search.'),
        findsOneWidget,
      );
    });

    testWidgets('shows a network error message with retry', (tester) async {
      fakeEvents.watchEventsError = const NetworkException(
        'No internet connection. Check your network and try again.',
      );

      await tester.pumpWidget(_app(container, const HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Could not load events'), findsOneWidget);
      expect(
        find.text('No internet connection. Check your network and try again.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('search filters the event list and clear restores it',
        (tester) async {
      final FakeEventRepository repository = _seededEvents();
      final ProviderContainer seeded = ProviderContainer(
        overrides: [
          eventRepositoryProvider.overrideWithValue(repository),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(() async {
        seeded.dispose();
        await repository.dispose();
      });

      await tester.pumpWidget(_app(seeded, const HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
      expect(find.text('Career Fair 2026'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('event-search')),
        'career',
      );
      await tester.pumpAndSettle();

      expect(find.text('Career Fair 2026'), findsOneWidget);
      expect(find.text('Flutter and Dart Workshop'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();

      expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
      expect(find.text('Career Fair 2026'), findsOneWidget);
    });

    testWidgets('category chips filter the event list', (tester) async {
      final FakeEventRepository repository = _seededEvents();
      final ProviderContainer seeded = ProviderContainer(
        overrides: [
          eventRepositoryProvider.overrideWithValue(repository),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(() async {
        seeded.dispose();
        await repository.dispose();
      });

      await tester.pumpWidget(_app(seeded, const HomeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Career'));
      await tester.pumpAndSettle();

      expect(find.text('Career Fair 2026'), findsOneWidget);
      expect(find.text('Flutter and Dart Workshop'), findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();

      expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
      expect(find.text('Career Fair 2026'), findsOneWidget);
    });

    testWidgets('search and category filter work together', (tester) async {
      final FakeEventRepository repository = _seededEvents();
      final ProviderContainer seeded = ProviderContainer(
        overrides: [
          eventRepositoryProvider.overrideWithValue(repository),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(() async {
        seeded.dispose();
        await repository.dispose();
      });

      await tester.pumpWidget(_app(seeded, const HomeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilterChip, 'Career'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('event-search')),
        'flutter',
      );
      await tester.pumpAndSettle();

      expect(find.text('Flutter and Dart Workshop'), findsNothing);
      expect(find.text('Career Fair 2026'), findsNothing);
      expect(
        find.text('No events found. Try another category or search.'),
        findsOneWidget,
      );
    });

    testWidgets('search with no match shows the empty message',
        (tester) async {
      final FakeEventRepository repository = _seededEvents();
      final ProviderContainer seeded = ProviderContainer(
        overrides: [
          eventRepositoryProvider.overrideWithValue(repository),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(() async {
        seeded.dispose();
        await repository.dispose();
      });

      await tester.pumpWidget(_app(seeded, const HomeScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('event-search')),
        'zzz!!!',
      );
      await tester.pumpAndSettle();

      expect(find.text('Flutter and Dart Workshop'), findsNothing);
      expect(find.text('Career Fair 2026'), findsNothing);
      expect(
        find.text('No events found. Try another category or search.'),
        findsOneWidget,
      );
    });

    testWidgets('whitespace-only search shows all events', (tester) async {
      final FakeEventRepository repository = _seededEvents();
      final ProviderContainer seeded = ProviderContainer(
        overrides: [
          eventRepositoryProvider.overrideWithValue(repository),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(() async {
        seeded.dispose();
        await repository.dispose();
      });

      await tester.pumpWidget(_app(seeded, const HomeScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('event-search')),
        '   ',
      );
      await tester.pumpAndSettle();

      expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
      expect(find.text('Career Fair 2026'), findsOneWidget);
    });

    testWidgets('every icon-only button on Home has a tooltip', (tester) async {
      final FakeEventRepository repository = _seededEvents();
      final ProviderContainer seeded = ProviderContainer(
        overrides: [
          eventRepositoryProvider.overrideWithValue(repository),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(() async {
        seeded.dispose();
        await repository.dispose();
      });

      await tester.pumpWidget(_app(seeded, const HomeScreen()));
      await tester.pumpAndSettle();

      final List<IconButton> buttons = tester
          .widgetList<IconButton>(find.byType(IconButton))
          .toList();
      expect(buttons, isNotEmpty);
      for (final IconButton button in buttons) {
        expect(button.tooltip, isNotNull);
        expect(button.tooltip, isNotEmpty);
      }
    });
  });

  group('EventDetailsScreen states', () {
    testWidgets('shows error state with retry on failure', (tester) async {
      fakeEvents.fetchEventError = const StorageException(
        'Could not load the event.',
      );

      await tester.pumpWidget(
        _app(container, const EventDetailsScreen(eventId: 'event-1')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Could not load event details'), findsOneWidget);
      expect(find.text('Could not load the event.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows empty state when event is not found', (tester) async {
      await tester.pumpWidget(
        _app(container, const EventDetailsScreen(eventId: 'missing')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Event not found'), findsOneWidget);
    });
  });

  group('CreateEditEventScreen states', () {
    testWidgets('shows error state with retry when loading fails',
        (tester) async {
      fakeEvents.fetchEventError = const StorageException(
        'Could not load the event.',
      );

      await tester.pumpWidget(
        _app(container, const CreateEditEventScreen(eventId: 'event-1')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Could not load the event'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows empty state when event is not found', (tester) async {
      await tester.pumpWidget(
        _app(container, const CreateEditEventScreen(eventId: 'missing')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Event not found'), findsOneWidget);
    });

    testWidgets('shows create form when creating a new event', (tester) async {
      await tester.pumpWidget(
        _app(container, const CreateEditEventScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Create Event'), findsWidgets);
      expect(find.byKey(const ValueKey<String>('event-title')), findsOneWidget);
    });
  });
}
