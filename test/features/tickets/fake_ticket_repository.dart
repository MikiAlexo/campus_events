import 'dart:async';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket_repository.dart';

/// Test double for [TicketRepository] with controllable success and failures.
class FakeTicketRepository implements TicketRepository {
  FakeTicketRepository({
    List<Registration>? registrations,
    List<Ticket>? tickets,
  }) : _registrations = List<Registration>.of(
         registrations ?? const <Registration>[],
       ),
       _tickets = List<Ticket>.of(tickets ?? const <Ticket>[]);

  final List<Registration> _registrations;
  final List<Ticket> _tickets;

  final StreamController<List<Registration>> _registrationsController =
      StreamController<List<Registration>>.broadcast();
  final StreamController<List<Ticket>> _ticketsController =
      StreamController<List<Ticket>>.broadcast();

  AppException? watchRegistrationsError;
  AppException? watchTicketsError;
  AppException? rsvpError;
  AppException? checkInError;

  /// When true, watch streams wait for [releaseStreams] before emitting.
  bool deferStreams = false;
  Completer<void>? _streamGate;

  /// When set, `checkInTicket` waits for this completer before finishing.
  Completer<void>? checkInGate;

  /// When set, `rsvpToEvent` waits for this completer before finishing.
  Completer<void>? rsvpGate;

  int rsvpCalls = 0;
  int checkInCalls = 0;
  int _nextId = 0;

  Future<void> _waitForStreams() async {
    if (deferStreams) {
      _streamGate ??= Completer<void>();
      await _streamGate!.future;
    }
  }

  void releaseStreams() {
    if (_streamGate != null && !_streamGate!.isCompleted) {
      _streamGate!.complete();
    }
    _streamGate = null;
    deferStreams = false;
  }

  void _emit() {
    if (!_registrationsController.isClosed) {
      _registrationsController.add(List<Registration>.unmodifiable(
        _registrations,
      ));
    }
    if (!_ticketsController.isClosed) {
      _ticketsController.add(List<Ticket>.unmodifiable(_tickets));
    }
  }

  @override
  Stream<List<Registration>> watchRegistrationsForUser(String userId) async* {
    if (watchRegistrationsError != null) {
      throw watchRegistrationsError!;
    }
    await _waitForStreams();
    if (watchRegistrationsError != null) {
      throw watchRegistrationsError!;
    }
    yield List<Registration>.unmodifiable(getRegistrationsForUser(userId));
    yield* _registrationsController.stream.map(
      (_) => List<Registration>.unmodifiable(getRegistrationsForUser(userId)),
    );
  }

  @override
  Stream<List<Ticket>> watchTicketsForUser(String userId) async* {
    if (watchTicketsError != null) {
      throw watchTicketsError!;
    }
    await _waitForStreams();
    if (watchTicketsError != null) {
      throw watchTicketsError!;
    }
    yield List<Ticket>.unmodifiable(getTicketsForUser(userId));
    yield* _ticketsController.stream.map(
      (_) => List<Ticket>.unmodifiable(getTicketsForUser(userId)),
    );
  }

  @override
  List<Registration> getRegistrationsForUser(String userId) {
    return _registrations
        .where((Registration reg) => reg.userId == userId)
        .toList(growable: false);
  }

  @override
  List<Ticket> getTicketsForUser(String userId) {
    final Set<String> registrationIds = getRegistrationsForUser(userId)
        .map((Registration reg) => reg.id)
        .toSet();
    return _tickets
        .where((Ticket ticket) => registrationIds.contains(ticket.registrationId))
        .toList(growable: false);
  }

  @override
  Future<Ticket> rsvpToEvent({
    required String userId,
    required String eventId,
  }) async {
    rsvpCalls++;
    if (rsvpGate != null) {
      await rsvpGate!.future;
    }
    if (rsvpError != null) {
      throw rsvpError!;
    }
    for (final Registration reg in _registrations) {
      if (reg.userId == userId && reg.eventId == eventId) {
        for (final Ticket ticket in _tickets) {
          if (ticket.registrationId == reg.id) {
            return ticket;
          }
        }
      }
    }
    _nextId++;
    final DateTime now = DateTime(2026, 12, 1, 10);
    final Registration registration = Registration(
      id: 'reg-$_nextId',
      userId: userId,
      eventId: eventId,
      registeredAt: now,
      status: RegistrationStatus.confirmed,
    );
    final Ticket ticket = Ticket(
      id: 'ticket-$_nextId',
      registrationId: registration.id,
      qrCodeValue: 'CAMPUS-EVT-$eventId-$userId-$_nextId',
      issuedAt: now,
      status: TicketStatus.valid,
    );
    _registrations.add(registration);
    _tickets.add(ticket);
    _emit();
    return ticket;
  }

  @override
  Future<Ticket?> checkInTicket(String qrCodeValue) async {
    checkInCalls++;
    if (checkInGate != null) {
      await checkInGate!.future;
    }
    if (checkInError != null) {
      throw checkInError!;
    }
    for (int i = 0; i < _tickets.length; i++) {
      final Ticket ticket = _tickets[i];
      if (ticket.qrCodeValue == qrCodeValue) {
        if (ticket.status == TicketStatus.checkedIn) {
          return ticket;
        }
        final Ticket updated = ticket.copyWith(
          status: TicketStatus.checkedIn,
          checkedInAt: DateTime(2026, 12, 1, 11),
        );
        _tickets[i] = updated;
        _emit();
        return updated;
      }
    }
    return null;
  }

  Future<void> dispose() async {
    await _registrationsController.close();
    await _ticketsController.close();
  }
}
