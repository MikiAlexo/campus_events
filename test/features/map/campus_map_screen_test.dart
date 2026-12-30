import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';
import 'package:campus_events_clubs/features/map/presentation/campus_map_screen.dart';

import '../events/fake_event_repository.dart';

Event _event() {
  return Event(
    id: 'event-1',
    title: 'Flutter and Dart Workshop',
    description: 'Event description',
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

const Venue _venue = Venue(
  id: 'venue-2',
  name: 'Tech Lab',
  building: 'Science Block',
  room: 'S201',
  capacity: 60,
  latitude: 9.0315,
  longitude: 38.7525,
);

Widget _app(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: const MaterialApp(home: CampusMapScreen()),
  );
}

void main() {
  testWidgets('CampusMapScreen lists venues and events', (tester) async {
    final FakeEventRepository events = FakeEventRepository(
      events: [_event()],
      venues: const [_venue],
    );
    addTearDown(events.dispose);
    final ProviderContainer container = ProviderContainer(
      overrides: [eventRepositoryProvider.overrideWithValue(events)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('Campus Map'), findsOneWidget);
    expect(find.text('Available Venues'), findsOneWidget);
    expect(find.text('Tech Lab'), findsOneWidget);
    expect(find.text('Science Block - Room S201'), findsOneWidget);
    expect(find.text('Capacity: 60'), findsOneWidget);
    expect(find.text('Upcoming Events'), findsOneWidget);
    expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
    expect(find.text('tech'), findsOneWidget);
  });

  testWidgets('CampusMapScreen handles empty venues and events',
      (tester) async {
    final FakeEventRepository events = FakeEventRepository();
    addTearDown(events.dispose);
    final ProviderContainer container = ProviderContainer(
      overrides: [eventRepositoryProvider.overrideWithValue(events)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('Campus Map'), findsOneWidget);
    expect(find.text('Available Venues'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
  });
}
