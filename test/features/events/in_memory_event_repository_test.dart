import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/features/events/data/in_memory_event_repository.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';

Event _newEvent({String id = 'event-new', String title = 'New Event'}) {
  return Event(
    id: id,
    title: title,
    description: 'A newly created event.',
    category: EventCategory.tech,
    startDateTime: DateTime(2024, 12, 30, 9),
    endDateTime: DateTime(2024, 12, 30, 11),
    agenda: 'Agenda',
    speakerName: 'Speaker',
    speakerBio: 'Bio',
    imageUrl: '',
    participantLimit: 20,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: 'venue-1',
  );
}

void main() {
  late InMemoryEventRepository repository;

  setUp(() {
    repository = InMemoryEventRepository();
  });

  group('InMemoryEventRepository lookups', () {
    test('returns null for unknown event, club, and venue ids', () async {
      expect(repository.getEventById('missing'), isNull);
      expect(await repository.fetchEventById('missing'), isNull);
      expect(repository.getClubById('missing'), isNull);
      expect(await repository.fetchClubById('missing'), isNull);
      expect(repository.getVenueById('missing'), isNull);
      expect(await repository.fetchVenueById('missing'), isNull);
    });

    test('returns seeded events, clubs, and venues', () async {
      expect(await repository.fetchEvents(), isNotEmpty);
      expect(await repository.fetchClubs(), hasLength(5));
      expect(await repository.fetchVenues(), hasLength(4));
      expect(await repository.fetchEventById('event-1'), isNotNull);
      expect(
        (await repository.fetchVenueById('venue-2'))?.name,
        equals('Tech Lab'),
      );
    });

    test('filterEvents matches the description text', () {
      final List<Event> results = repository.filterEvents(
        query: 'swiss-system',
      );

      expect(results.map((Event e) => e.id), equals(['event-11']));
    });

    test('filterEvents combines category and query', () {
      final List<Event> results = repository.filterEvents(
        category: EventCategory.tech,
        query: 'flutter',
      );

      expect(results.map((Event e) => e.id), equals(['event-1']));
      expect(
        repository.filterEvents(category: EventCategory.arts, query: 'zzz'),
        isEmpty,
      );
    });
  });

  group('InMemoryEventRepository mutation failures', () {
    test('updateEvent throws when the event id is not found', () async {
      final Event missing = _newEvent(id: 'missing');

      await expectLater(
        repository.updateEvent(missing),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('InMemoryEventRepository stream updates', () {
    test('createEvent emits the new event on watchEvents', () async {
      final List<List<Event>> emissions = <List<Event>>[];
      final subscription = repository.watchEvents().listen(emissions.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      final int initialCount = emissions.last.length;
      await repository.createEvent(_newEvent());
      await pumpEventQueue();

      expect(emissions.last, hasLength(initialCount + 1));
      expect(emissions.last.last.title, equals('New Event'));
    });

    test('updateEvent replaces the stored event', () async {
      final Event updated = repository
          .getEventById('event-1')!
          .copyWith(title: 'Updated Title');

      await repository.updateEvent(updated);

      expect(
        repository.getEventById('event-1')?.title,
        equals('Updated Title'),
      );
    });
  });
}
