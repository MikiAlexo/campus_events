import 'dart:async';

import 'package:drift/drift.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/tickets/data/local/app_database.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket_repository.dart';

/// Drift (SQLite) implementation of [TicketRepository].
///
/// Registrations and tickets stay on the device across app restarts.
/// Database failures are reported as [StorageException].
class DriftTicketRepository implements TicketRepository {
  DriftTicketRepository(this._db);

  final LocalDatabase _db;
  final Map<String, List<Registration>> _registrationCache =
      <String, List<Registration>>{};
  final Map<String, List<Ticket>> _ticketCache = <String, List<Ticket>>{};

  // ── Streams ───────────────────────────────────────────────────────────────

  @override
  Stream<List<Registration>> watchRegistrationsForUser(String userId) {
    final Selectable<RegistrationRow> query = _db.select(_db.registrations)
      ..where((Registrations table) => table.userId.equals(userId))
      ..orderBy([
        (Registrations table) => OrderingTerm.asc(table.registeredAt),
      ]);
    return _guardStream(
      query.watch().map((List<RegistrationRow> rows) {
        final List<Registration> registrations = rows
            .map(_registrationFromRow)
            .toList(growable: false);
        _registrationCache[userId] = registrations;
        return registrations;
      }),
      'Could not load your registrations.',
    );
  }

  @override
  Stream<List<Ticket>> watchTicketsForUser(String userId) {
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        _db.select(_db.tickets).join([
          innerJoin(
            _db.registrations,
            _db.registrations.id.equalsExp(_db.tickets.registrationId),
          ),
        ])
          ..where(_db.registrations.userId.equals(userId))
          ..orderBy([OrderingTerm.asc(_db.tickets.issuedAt)]);

    return _guardStream(
      query.watch().map((List<TypedResult> rows) {
        final List<Ticket> tickets = rows
            .map((TypedResult row) => _ticketFromRow(row.readTable(_db.tickets)))
            .toList(growable: false);
        _ticketCache[userId] = tickets;
        return tickets;
      }),
      'Could not load your tickets.',
    );
  }

  // ── Writes ────────────────────────────────────────────────────────────────

  @override
  Future<Ticket> rsvpToEvent({
    required String userId,
    required String eventId,
  }) async {
    final String cleanUserId = userId.trim();
    final String cleanEventId = eventId.trim();
    if (cleanUserId.isEmpty || cleanEventId.isEmpty) {
      throw const StorageException(
        'A user and an event are required to create an RSVP.',
      );
    }

    try {
      return await _db.transaction(() async {
        final RegistrationRow? existingRegistration =
            await (_db.select(_db.registrations)..where(
                  (Registrations table) =>
                      table.userId.equals(cleanUserId) &
                      table.eventId.equals(cleanEventId),
                ))
                .getSingleOrNull();

        final DateTime now = DateTime.now();
        if (existingRegistration != null) {
          final TicketRow? existingTicket =
              await (_db.select(_db.tickets)..where(
                    (Tickets table) =>
                        table.registrationId.equals(existingRegistration.id),
                  ))
                  .getSingleOrNull();
          if (existingTicket != null) {
            return _ticketFromRow(existingTicket);
          }

          final Ticket ticket = _newTicket(
            registrationId: existingRegistration.id,
            userId: cleanUserId,
            eventId: cleanEventId,
            now: now,
          );
          await _insertTicket(ticket);
          return ticket;
        }

        final Registration registration = _newRegistration(
          userId: cleanUserId,
          eventId: cleanEventId,
          now: now,
        );
        await _db
            .into(_db.registrations)
            .insert(
              RegistrationsCompanion.insert(
                id: registration.id,
                userId: registration.userId,
                eventId: registration.eventId,
                registeredAt: registration.registeredAt,
                status: registration.status.name,
              ),
            );

        final Ticket ticket = _newTicket(
          registrationId: registration.id,
          userId: cleanUserId,
          eventId: cleanEventId,
          now: now,
        );
        await _insertTicket(ticket);
        return ticket;
      });
    } catch (error) {
      throw _mapError(error, 'Could not save your RSVP.');
    }
  }

  @override
  Future<Ticket?> checkInTicket(String qrCodeValue) async {
    final String code = qrCodeValue.trim();
    if (code.isEmpty) {
      return null;
    }

    try {
      return await _db.transaction(() async {
        final TicketRow? existing =
            await (_db.select(_db.tickets)..where(
                  (Tickets table) => table.qrCodeValue.equals(code),
                ))
                .getSingleOrNull();
        if (existing == null) {
          return null;
        }
        if (existing.status == TicketStatus.checkedIn.name) {
          return _ticketFromRow(existing);
        }

        // Drift stores DateTimes with second precision by default.
        final DateTime now = DateTime.now();
        final DateTime checkedInAt = DateTime.fromMillisecondsSinceEpoch(
          (now.millisecondsSinceEpoch ~/ 1000) * 1000,
        );
        await (_db.update(_db.tickets)..where(
              (Tickets table) => table.id.equals(existing.id),
            ))
            .write(
              TicketsCompanion(
                status: Value<String>(TicketStatus.checkedIn.name),
                checkedInAt: Value<DateTime>(checkedInAt),
              ),
            );
        return _ticketFromRow(
          existing.copyWith(
            status: TicketStatus.checkedIn.name,
            checkedInAt: Value<DateTime>(checkedInAt),
          ),
        );
      });
    } catch (error) {
      throw _mapError(error, 'Could not check in the ticket.');
    }
  }

  // ── Synchronous cache accessors ───────────────────────────────────────────

  @override
  List<Registration> getRegistrationsForUser(String userId) {
    return _registrationCache[userId] ?? const <Registration>[];
  }

  @override
  List<Ticket> getTicketsForUser(String userId) {
    return _ticketCache[userId] ?? const <Ticket>[];
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Registration _newRegistration({
    required String userId,
    required String eventId,
    required DateTime now,
  }) {
    return Registration(
      id: _newId('reg', now),
      userId: userId,
      eventId: eventId,
      registeredAt: now,
      status: RegistrationStatus.confirmed,
    );
  }

  Ticket _newTicket({
    required String registrationId,
    required String userId,
    required String eventId,
    required DateTime now,
  }) {
    final String id = _newId('ticket', now);
    return Ticket(
      id: id,
      registrationId: registrationId,
      qrCodeValue: 'CAMPUS-EVT-$eventId-$userId-$id',
      issuedAt: now,
      status: TicketStatus.valid,
    );
  }

  Future<void> _insertTicket(Ticket ticket) {
    return _db
        .into(_db.tickets)
        .insert(
          TicketsCompanion.insert(
            id: ticket.id,
            registrationId: ticket.registrationId,
            qrCodeValue: ticket.qrCodeValue,
            issuedAt: ticket.issuedAt,
            status: ticket.status.name,
            checkedInAt: Value<DateTime?>(ticket.checkedInAt),
          ),
        );
  }

  String _newId(String prefix, DateTime now) {
    return '$prefix-${now.microsecondsSinceEpoch}-${_idSuffix()}';
  }

  static int _idCounter = 0;

  String _idSuffix() {
    _idCounter = (_idCounter + 1) % 1000000;
    return _idCounter.toString();
  }

  Registration _registrationFromRow(RegistrationRow row) {
    return Registration(
      id: row.id,
      userId: row.userId,
      eventId: row.eventId,
      registeredAt: row.registeredAt,
      status: _registrationStatusFromName(row.status),
    );
  }

  Ticket _ticketFromRow(TicketRow row) {
    return Ticket(
      id: row.id,
      registrationId: row.registrationId,
      qrCodeValue: row.qrCodeValue,
      issuedAt: row.issuedAt,
      status: _ticketStatusFromName(row.status),
      checkedInAt: row.checkedInAt,
    );
  }

  RegistrationStatus _registrationStatusFromName(String name) {
    for (final RegistrationStatus status in RegistrationStatus.values) {
      if (status.name == name) {
        return status;
      }
    }
    return RegistrationStatus.confirmed;
  }

  TicketStatus _ticketStatusFromName(String name) {
    for (final TicketStatus status in TicketStatus.values) {
      if (status.name == name) {
        return status;
      }
    }
    return TicketStatus.valid;
  }

  Stream<T> _guardStream<T>(Stream<T> source, String message) {
    return source.transform(
      StreamTransformer<T, T>.fromHandlers(
        handleData: (T data, EventSink<T> sink) => sink.add(data),
        handleError: (Object error, StackTrace stackTrace, EventSink<T> sink) {
          sink.addError(_mapError(error, message), stackTrace);
        },
      ),
    );
  }

  AppException _mapError(Object error, String message) {
    if (error is AppException) {
      return error;
    }
    return StorageException(message, cause: error);
  }
}
