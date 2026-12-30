import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/features/tickets/data/in_memory_ticket_repository.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';

void main() {
  late InMemoryTicketRepository repository;

  setUp(() {
    repository = InMemoryTicketRepository();
  });

  tearDown(() async {
    await repository.dispose();
  });

  group('InMemoryTicketRepository failures', () {
    test('checkInTicket returns null for an unknown QR code', () async {
      expect(await repository.checkInTicket('UNKNOWN-CODE'), isNull);
    });
  });

  group('InMemoryTicketRepository RSVP and check-in', () {
    test('returns the same ticket when RSVP is repeated', () async {
      final Ticket first = await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-9',
      );
      final Ticket second = await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-9',
      );

      expect(second.id, equals(first.id));
      expect(
        repository.getRegistrationsForUser('user-student-1'),
        hasLength(4),
      );
    });

    test('marks a ticket as checked in and keeps the first status', () async {
      final Ticket ticket = await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-9',
      );

      final Ticket? checked = await repository.checkInTicket(
        ticket.qrCodeValue,
      );
      expect(checked?.status, equals(TicketStatus.checkedIn));
      expect(checked?.checkedInAt, isNotNull);

      final Ticket? again = await repository.checkInTicket(
        ticket.qrCodeValue,
      );
      expect(again?.status, equals(TicketStatus.checkedIn));
    });

    test('returns an empty list for a user with no tickets', () async {
      expect(repository.getRegistrationsForUser('nobody'), isEmpty);
      expect(repository.getTicketsForUser('nobody'), isEmpty);
    });

    test('watch streams emit after a new RSVP', () async {
      final List<List<Registration>> emissions = <List<Registration>>[];
      final subscription = repository
          .watchRegistrationsForUser('user-student-1')
          .listen(emissions.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      final int initialCount = emissions.last.length;

      await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-9',
      );
      await pumpEventQueue();

      expect(emissions.last, hasLength(initialCount + 1));
    });
  });
}
