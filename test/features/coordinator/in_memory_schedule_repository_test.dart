import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/features/coordinator/data/in_memory_schedule_repository.dart';
import 'package:campus_events_clubs/features/coordinator/domain/schedule_repository.dart';
import 'package:campus_events_clubs/features/events/data/in_memory_event_repository.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';

void main() {
  late InMemoryEventRepository events;
  late InMemoryScheduleRepository schedule;

  setUp(() {
    events = InMemoryEventRepository();
    schedule = InMemoryScheduleRepository(eventRepository: events);
  });

  group('InMemoryScheduleRepository bookings', () {
    test('returns the events for a venue sorted by start time', () async {
      final List<Event> bookings = await schedule.getEventsForVenue('venue-2');

      expect(
        bookings.map((Event e) => e.id),
        equals(['event-1', 'event-2', 'event-11']),
      );
    });

    test('returns an empty list for a venue with no events', () async {
      expect(await schedule.getEventsForVenue('venue-missing'), isEmpty);
    });
  });

  group('InMemoryScheduleRepository conflicts', () {
    test('finds the overlapping venue-2 conflict', () async {
      final List<VenueConflict> conflicts = await schedule.findVenueConflicts();

      expect(conflicts, hasLength(1));
      final VenueConflict conflict = conflicts.single;
      expect(conflict.venue.id, equals('venue-2'));
      expect(
        <String>{conflict.firstEvent.id, conflict.secondEvent.id},
        equals(<String>{'event-1', 'event-2'}),
      );
    });

    test('reports no conflicts when events do not overlap', () async {
      await events.updateEvent(
        events.getEventById('event-2')!.copyWith(
          startDateTime: DateTime(2024, 12, 5, 13),
          endDateTime: DateTime(2024, 12, 5, 15),
        ),
      );

      expect(await schedule.findVenueConflicts(), isEmpty);
    });
  });
}
