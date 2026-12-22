import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/data/firestore_data_source.dart';
import 'package:campus_events_clubs/features/events/data/firestore_event_mapper.dart';
import 'package:campus_events_clubs/features/events/domain/club.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/event_repository.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';

/// Cloud Firestore implementation of [EventRepository].
///
/// Events and clubs are read live from the `events` and `clubs` collections.
/// Venues are static campus data shared with the schedule and map screens.
class FirestoreEventRepository implements EventRepository {
  FirestoreEventRepository({
    FirestoreDataSource? dataSource,
    List<Venue>? venues,
  }) : _dataSource =
           dataSource ?? FirebaseFirestoreDataSource(FirebaseFirestore.instance),
       _venues = venues ?? _defaultVenues;

  static const String _eventsCollection = 'events';
  static const String _clubsCollection = 'clubs';

  static const List<Venue> _defaultVenues = <Venue>[
    Venue(
      id: 'venue-1',
      name: 'Main Auditorium',
      building: 'Central Hall',
      room: 'A100',
      capacity: 500,
      latitude: 9.0310,
      longitude: 38.7520,
    ),
    Venue(
      id: 'venue-2',
      name: 'Tech Lab',
      building: 'Science Block',
      room: 'S201',
      capacity: 60,
      latitude: 9.0315,
      longitude: 38.7525,
    ),
    Venue(
      id: 'venue-3',
      name: 'Innovation Hub',
      building: 'Engineering Block',
      room: 'E301',
      capacity: 100,
      latitude: 9.0320,
      longitude: 38.7530,
    ),
    Venue(
      id: 'venue-4',
      name: 'Open Amphitheatre',
      building: 'Campus Grounds',
      room: 'Outdoor',
      capacity: 1000,
      latitude: 9.0305,
      longitude: 38.7515,
    ),
  ];

  final FirestoreDataSource _dataSource;
  final List<Venue> _venues;

  List<Event> _cachedEvents = const <Event>[];
  List<Club> _cachedClubs = const <Club>[];

  // ── Events ────────────────────────────────────────────────────────────────

  @override
  Stream<List<Event>> watchEvents() {
    final Stream<List<Event>> source = _dataSource
        .watchCollection(_eventsCollection)
        .map((List<Map<String, dynamic>> documents) {
          final List<Event> events = documents.map(eventFromFirestore).toList()
            ..sort(
              (Event a, Event b) => a.startDateTime.compareTo(b.startDateTime),
            );
          _cachedEvents = List<Event>.unmodifiable(events);
          return _cachedEvents;
        });
    return _guardStream(source, 'Could not load events.');
  }

  @override
  Future<List<Event>> fetchEvents() async {
    try {
      final List<Map<String, dynamic>> documents = await _dataSource
          .fetchCollection(_eventsCollection);
      final List<Event> events = documents.map(eventFromFirestore).toList()
        ..sort(
          (Event a, Event b) => a.startDateTime.compareTo(b.startDateTime),
        );
      _cachedEvents = List<Event>.unmodifiable(events);
      return _cachedEvents;
    } catch (error) {
      throw _mapError(error, 'Could not load events.');
    }
  }

  @override
  Future<Event?> fetchEventById(String id) async {
    try {
      final Map<String, dynamic>? document = await _dataSource.fetchDocument(
        _eventsCollection,
        id,
      );
      if (document == null) {
        return null;
      }
      return eventFromFirestore(document);
    } catch (error) {
      throw _mapError(error, 'Could not load the event.');
    }
  }

  @override
  Future<Event> createEvent(Event event) async {
    try {
      await _dataSource.setDocument(
        _eventsCollection,
        event.id,
        eventToFirestore(event),
      );
      _upsertCachedEvent(event);
      return event;
    } catch (error) {
      throw _mapError(error, 'Could not create the event.');
    }
  }

  @override
  Future<Event> updateEvent(Event event) async {
    try {
      await _dataSource.setDocument(
        _eventsCollection,
        event.id,
        eventToFirestore(event),
      );
      _upsertCachedEvent(event);
      return event;
    } catch (error) {
      throw _mapError(error, 'Could not update the event.');
    }
  }

  /// Synchronous access to the last events received from Firestore.
  @override
  List<Event> getEvents() => _cachedEvents;

  @override
  Event? getEventById(String id) {
    for (final Event event in _cachedEvents) {
      if (event.id == id) {
        return event;
      }
    }
    return null;
  }

  @override
  List<Event> filterEvents({EventCategory? category, String? query}) {
    final List<Event> result = <Event>[];
    for (final Event event in _cachedEvents) {
      final bool categoryMatches =
          category == null || event.category == category;
      bool queryMatches = true;
      if (query != null && query.isNotEmpty) {
        final String lowerQuery = query.toLowerCase();
        final bool inTitle = event.title.toLowerCase().contains(lowerQuery);
        final bool inDescription = event.description.toLowerCase().contains(
          lowerQuery,
        );
        queryMatches = inTitle || inDescription;
      }
      if (categoryMatches && queryMatches) {
        result.add(event);
      }
    }
    return result;
  }

  // ── Clubs ─────────────────────────────────────────────────────────────────

  @override
  Stream<List<Club>> watchClubs() {
    final Stream<List<Club>> source = _dataSource
        .watchCollection(_clubsCollection)
        .map((List<Map<String, dynamic>> documents) {
          final List<Club> clubs = documents.map(clubFromFirestore).toList();
          _cachedClubs = List<Club>.unmodifiable(clubs);
          return _cachedClubs;
        });
    return _guardStream(source, 'Could not load clubs.');
  }

  @override
  Future<List<Club>> fetchClubs() async {
    try {
      final List<Map<String, dynamic>> documents = await _dataSource
          .fetchCollection(_clubsCollection);
      final List<Club> clubs = documents.map(clubFromFirestore).toList();
      _cachedClubs = List<Club>.unmodifiable(clubs);
      return _cachedClubs;
    } catch (error) {
      throw _mapError(error, 'Could not load clubs.');
    }
  }

  @override
  Future<Club?> fetchClubById(String id) async {
    try {
      final Map<String, dynamic>? document = await _dataSource.fetchDocument(
        _clubsCollection,
        id,
      );
      if (document == null) {
        return null;
      }
      return clubFromFirestore(document);
    } catch (error) {
      throw _mapError(error, 'Could not load the club.');
    }
  }

  @override
  List<Club> getClubs() => _cachedClubs;

  @override
  Club? getClubById(String id) {
    for (final Club club in _cachedClubs) {
      if (club.id == id) {
        return club;
      }
    }
    return null;
  }

  // ── Venues ────────────────────────────────────────────────────────────────

  @override
  Future<List<Venue>> fetchVenues() async => List<Venue>.unmodifiable(_venues);

  @override
  Future<Venue?> fetchVenueById(String id) async => getVenueById(id);

  @override
  List<Venue> getVenues() => _venues;

  @override
  Venue? getVenueById(String id) {
    for (final Venue venue in _venues) {
      if (venue.id == id) {
        return venue;
      }
    }
    return null;
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _upsertCachedEvent(Event event) {
    final List<Event> events = List<Event>.of(_cachedEvents);
    final int index = events.indexWhere((Event item) => item.id == event.id);
    if (index == -1) {
      events.add(event);
    } else {
      events[index] = event;
    }
    events.sort(
      (Event a, Event b) => a.startDateTime.compareTo(b.startDateTime),
    );
    _cachedEvents = List<Event>.unmodifiable(events);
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
