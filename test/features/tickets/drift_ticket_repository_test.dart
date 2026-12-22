import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/tickets/data/drift_ticket_repository.dart';
import 'package:campus_events_clubs/features/tickets/data/local/app_database.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  late LocalDatabase db;
  late DriftTicketRepository repository;

  setUp(() {
    db = LocalDatabase.memory();
    repository = DriftTicketRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftTicketRepository RSVP', () {
    test('creates a registration and a valid ticket', () async {
      final Ticket ticket = await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-1',
      );

      expect(ticket.registrationId, isNotEmpty);
      expect(ticket.qrCodeValue, contains('event-1'));
      expect(ticket.qrCodeValue, contains('user-student-1'));
      expect(ticket.status, equals(TicketStatus.valid));
      expect(ticket.checkedInAt, isNull);

      final List<Registration> registrations = await repository
          .watchRegistrationsForUser('user-student-1')
          .first;
      expect(registrations, hasLength(1));
      expect(registrations.single.eventId, equals('event-1'));
      expect(registrations.single.status, equals(RegistrationStatus.confirmed));

      final List<Ticket> tickets = await repository
          .watchTicketsForUser('user-student-1')
          .first;
      expect(tickets, hasLength(1));
      expect(tickets.single.id, equals(ticket.id));
    });

    test('returns the same ticket when the user RSVPs again', () async {
      final Ticket first = await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-1',
      );
      final Ticket second = await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-1',
      );

      expect(second.id, equals(first.id));
      expect(second.qrCodeValue, equals(first.qrCodeValue));

      final List<Registration> registrations = await repository
          .watchRegistrationsForUser('user-student-1')
          .first;
      final List<Ticket> tickets = await repository
          .watchTicketsForUser('user-student-1')
          .first;
      expect(registrations, hasLength(1));
      expect(tickets, hasLength(1));
    });

    test('keeps each user separate', () async {
      await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-1',
      );
      await repository.rsvpToEvent(
        userId: 'user-student-2',
        eventId: 'event-1',
      );

      final List<Ticket> firstUser = await repository
          .watchTicketsForUser('user-student-1')
          .first;
      final List<Ticket> secondUser = await repository
          .watchTicketsForUser('user-student-2')
          .first;
      final List<Ticket> otherUser = await repository
          .watchTicketsForUser('user-nobody')
          .first;

      expect(firstUser, hasLength(1));
      expect(secondUser, hasLength(1));
      expect(otherUser, isEmpty);
      expect(firstUser.single.id, isNot(equals(secondUser.single.id)));
    });

    test('rejects an empty user id or event id', () async {
      await expectLater(
        repository.rsvpToEvent(userId: ' ', eventId: 'event-1'),
        throwsA(isA<StorageException>()),
      );
      await expectLater(
        repository.rsvpToEvent(userId: 'user-student-1', eventId: ''),
        throwsA(isA<StorageException>()),
      );

      final List<Registration> registrations = await repository
          .watchRegistrationsForUser('user-student-1')
          .first;
      expect(registrations, isEmpty);
    });

    test('watch streams emit again after a new RSVP', () async {
      final List<List<Registration>> emissions = <List<Registration>>[];
      final subscription = repository
          .watchRegistrationsForUser('user-student-1')
          .listen(emissions.add);
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      expect(emissions.last, isEmpty);

      await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-2',
      );
      await pumpEventQueue();

      expect(emissions.last, hasLength(1));
      expect(emissions.last.single.eventId, equals('event-2'));
    });
  });

  group('DriftTicketRepository check-in', () {
    test('marks a ticket as checked in and keeps the first check-in time',
        () async {
      final Ticket ticket = await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-1',
      );

      final Ticket? checked = await repository.checkInTicket(
        ticket.qrCodeValue,
      );
      expect(checked, isNotNull);
      expect(checked!.status, equals(TicketStatus.checkedIn));
      expect(checked.checkedInAt, isNotNull);

      final Ticket? checkedAgain = await repository.checkInTicket(
        ticket.qrCodeValue,
      );
      expect(checkedAgain!.status, equals(TicketStatus.checkedIn));
      expect(checkedAgain.checkedInAt, equals(checked.checkedInAt));

      final List<Ticket> tickets = await repository
          .watchTicketsForUser('user-student-1')
          .first;
      expect(tickets.single.status, equals(TicketStatus.checkedIn));
    });

    test('returns null for an unknown or empty QR code', () async {
      await repository.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-1',
      );

      expect(await repository.checkInTicket('not-a-ticket'), isNull);
      expect(await repository.checkInTicket('   '), isNull);
    });
  });

  group('DriftTicketRepository failures', () {
    late DriftTicketRepository brokenRepository;

    setUp(() async {
      // A directory is not a valid SQLite file, so opening it fails.
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'campus_events_broken_',
      );
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });
      final LocalDatabase brokenDb = LocalDatabase(
        NativeDatabase(File(tempDir.path)),
      );
      addTearDown(() async {
        try {
          await brokenDb.close();
        } catch (_) {
          // The database never opened.
        }
      });
      brokenRepository = DriftTicketRepository(brokenDb);
    });

    test('throws StorageException when the database cannot open', () async {
      await expectLater(
        brokenRepository.rsvpToEvent(
          userId: 'user-student-1',
          eventId: 'event-1',
        ),
        throwsA(isA<StorageException>()),
      );
      await expectLater(
        brokenRepository.checkInTicket('any-code'),
        throwsA(isA<StorageException>()),
      );
    });

    test('watch streams report StorageException when the database fails',
        () async {
      await expectLater(
        brokenRepository.watchRegistrationsForUser('user-student-1'),
        emitsError(isA<StorageException>()),
      );
      await expectLater(
        brokenRepository.watchTicketsForUser('user-student-1'),
        emitsError(isA<StorageException>()),
      );
    });
  });

  group('DriftTicketRepository persistence', () {
    test('saves RSVPs and tickets across database reopen', () async {
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'campus_events_drift_',
      );
      final File file = File(p.join(tempDir.path, 'tickets.sqlite'));
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      final LocalDatabase firstDb = LocalDatabase(NativeDatabase(file));
      final DriftTicketRepository firstRepo = DriftTicketRepository(firstDb);
      final Ticket ticket = await firstRepo.rsvpToEvent(
        userId: 'user-student-1',
        eventId: 'event-1',
      );
      await firstDb.close();

      final LocalDatabase secondDb = LocalDatabase(NativeDatabase(file));
      addTearDown(secondDb.close);
      final DriftTicketRepository secondRepo = DriftTicketRepository(secondDb);

      final List<Registration> registrations = await secondRepo
          .watchRegistrationsForUser('user-student-1')
          .first;
      final List<Ticket> tickets = await secondRepo
          .watchTicketsForUser('user-student-1')
          .first;

      expect(registrations, hasLength(1));
      expect(registrations.single.eventId, equals('event-1'));
      expect(tickets, hasLength(1));
      expect(tickets.single.id, equals(ticket.id));
      expect(tickets.single.qrCodeValue, equals(ticket.qrCodeValue));

      final Ticket? checked = await secondRepo.checkInTicket(
        ticket.qrCodeValue,
      );
      expect(checked?.status, equals(TicketStatus.checkedIn));
    });
  });
}
