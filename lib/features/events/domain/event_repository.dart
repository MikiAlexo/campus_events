import 'package:campus_events_clubs/features/events/domain/club.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';

/// Contract for reading and managing campus events, clubs, and venues.
abstract interface class EventRepository {
  /// Live stream of all events, used by the Firestore-backed UI.
  Stream<List<Event>> watchEvents();

  /// Live stream of all clubs, used by the Firestore-backed UI.
  Stream<List<Club>> watchClubs();

  /// Fetches all events once.
  Future<List<Event>> fetchEvents();

  /// Fetches a single event by id, or `null` when not found.
  Future<Event?> fetchEventById(String id);

  /// Fetches all clubs once.
  Future<List<Club>> fetchClubs();

  /// Fetches a single club by id, or `null` when not found.
  Future<Club?> fetchClubById(String id);

  /// Fetches all campus venues once.
  Future<List<Venue>> fetchVenues();

  /// Fetches a single venue by id, or `null` when not found.
  Future<Venue?> fetchVenueById(String id);

  /// Synchronous cache accessors kept for callers that do not await.
  List<Event> getEvents();
  Event? getEventById(String id);
  List<Event> filterEvents({EventCategory? category, String? query});
  Future<Event> createEvent(Event event);
  Future<Event> updateEvent(Event event);
  List<Club> getClubs();
  Club? getClubById(String id);
  List<Venue> getVenues();
  Venue? getVenueById(String id);
}
