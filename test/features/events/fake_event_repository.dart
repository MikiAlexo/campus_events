import 'dart:async';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/domain/club.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/event_repository.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';

/// Test double for [EventRepository] with controllable success and failures.
class FakeEventRepository implements EventRepository {
  FakeEventRepository({
    List<Event>? events,
    List<Club>? clubs,
    List<Venue>? venues,
  }) : _events = List<Event>.of(events ?? const <Event>[]),
       _clubs = List<Club>.of(clubs ?? const <Club>[]),
       _venues = List<Venue>.of(venues ?? const <Venue>[]);

  final List<Event> _events;
  final List<Club> _clubs;
  final List<Venue> _venues;
  final StreamController<List<Event>> _eventsController =
      StreamController<List<Event>>.broadcast();
  final StreamController<List<Club>> _clubsController =
      StreamController<List<Club>>.broadcast();

  AppException? fetchEventsError;
  AppException? fetchEventError;
  AppException? fetchClubsError;
  AppException? createError;
  AppException? updateError;
  AppException? watchEventsError;

  /// When true, `watchEvents` waits for [emitEvents] instead of emitting at
  /// once. Use this to test loading states.
  bool deferWatchEvents = false;
  Completer<void>? _watchGate;

  int createCalls = 0;
  int updateCalls = 0;

  @override
  Stream<List<Event>> watchEvents() async* {
    if (watchEventsError != null) {
      throw watchEventsError!;
    }
    if (deferWatchEvents) {
      _watchGate = Completer<void>();
      await _watchGate!.future;
      if (watchEventsError != null) {
        throw watchEventsError!;
      }
    }
    yield List<Event>.unmodifiable(_events);
    yield* _eventsController.stream;
  }

  void emitEvents(List<Event> events) {
    _events
      ..clear()
      ..addAll(events);
    if (_watchGate != null && !_watchGate!.isCompleted) {
      _watchGate!.complete();
    }
    if (!_eventsController.isClosed) {
      _eventsController.add(List<Event>.unmodifiable(_events));
    }
  }

  @override
  Stream<List<Club>> watchClubs() async* {
    if (fetchClubsError != null) {
      throw fetchClubsError!;
    }
    yield List<Club>.unmodifiable(_clubs);
    yield* _clubsController.stream;
  }

  @override
  Future<List<Event>> fetchEvents() async {
    if (fetchEventsError != null) {
      throw fetchEventsError!;
    }
    return List<Event>.unmodifiable(_events);
  }

  @override
  Future<Event?> fetchEventById(String id) async {
    if (fetchEventError != null) {
      throw fetchEventError!;
    }
    return getEventById(id);
  }

  @override
  Future<List<Club>> fetchClubs() async {
    if (fetchClubsError != null) {
      throw fetchClubsError!;
    }
    return List<Club>.unmodifiable(_clubs);
  }

  @override
  Future<Club?> fetchClubById(String id) async {
    if (fetchClubsError != null) {
      throw fetchClubsError!;
    }
    return getClubById(id);
  }

  @override
  Future<List<Venue>> fetchVenues() async => List<Venue>.unmodifiable(_venues);

  @override
  Future<Venue?> fetchVenueById(String id) async => getVenueById(id);

  @override
  List<Event> getEvents() => List<Event>.unmodifiable(_events);

  @override
  Event? getEventById(String id) {
    for (final Event event in _events) {
      if (event.id == id) {
        return event;
      }
    }
    return null;
  }

  @override
  List<Event> filterEvents({EventCategory? category, String? query}) {
    return _events.where((Event event) {
      final bool categoryMatches =
          category == null || event.category == category;
      bool queryMatches = true;
      if (query != null && query.isNotEmpty) {
        final String lowerQuery = query.toLowerCase();
        queryMatches =
            event.title.toLowerCase().contains(lowerQuery) ||
            event.description.toLowerCase().contains(lowerQuery);
      }
      return categoryMatches && queryMatches;
    }).toList();
  }

  @override
  Future<Event> createEvent(Event event) async {
    createCalls++;
    if (createError != null) {
      throw createError!;
    }
    _events.add(event);
    if (!_eventsController.isClosed) {
      _eventsController.add(List<Event>.unmodifiable(_events));
    }
    return event;
  }

  @override
  Future<Event> updateEvent(Event event) async {
    updateCalls++;
    if (updateError != null) {
      throw updateError!;
    }
    final int index = _events.indexWhere((Event item) => item.id == event.id);
    if (index == -1) {
      throw const StorageException('Event not found.');
    }
    _events[index] = event;
    if (!_eventsController.isClosed) {
      _eventsController.add(List<Event>.unmodifiable(_events));
    }
    return event;
  }

  @override
  List<Club> getClubs() => List<Club>.unmodifiable(_clubs);

  @override
  Club? getClubById(String id) {
    for (final Club club in _clubs) {
      if (club.id == id) {
        return club;
      }
    }
    return null;
  }

  @override
  List<Venue> getVenues() => List<Venue>.unmodifiable(_venues);

  @override
  Venue? getVenueById(String id) {
    for (final Venue venue in _venues) {
      if (venue.id == id) {
        return venue;
      }
    }
    return null;
  }

  Future<void> dispose() async {
    await _eventsController.close();
    await _clubsController.close();
  }
}
