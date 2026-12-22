import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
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
