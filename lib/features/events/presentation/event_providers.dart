import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/features/events/domain/club.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/event_repository.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';

/// Live stream of campus events from the active repository.
final eventsProvider = StreamProvider<List<Event>>((ref) {
  return ref.watch(eventRepositoryProvider).watchEvents();
});

/// Live stream of campus clubs from the active repository.
final clubsProvider = StreamProvider<List<Club>>((ref) {
  return ref.watch(eventRepositoryProvider).watchClubs();
});

/// Current search and category filter for the Home screen.
class EventFilter {
  const EventFilter({this.category, this.query = ''});

  final EventCategory? category;
  final String query;

  EventFilter copyWith({
    Object? category = _unset,
    String? query,
  }) {
    return EventFilter(
      category: identical(category, _unset)
          ? this.category
          : category as EventCategory?,
      query: query ?? this.query,
    );
  }

  static const Object _unset = Object();
}

final eventFilterProvider =
    NotifierProvider.autoDispose<EventFilterNotifier, EventFilter>(
      EventFilterNotifier.new,
    );

class EventFilterNotifier extends Notifier<EventFilter> {
  @override
  EventFilter build() => const EventFilter();

  void setCategory(EventCategory? category) {
    state = state.copyWith(category: category);
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }
}

/// Events after applying the current category and search query filter.
final filteredEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  final EventFilter filter = ref.watch(eventFilterProvider);
  final eventsAsync = ref.watch(eventsProvider);
  final repository = ref.watch(eventRepositoryProvider);
  return eventsAsync.whenData(
    (List<Event> _) => repository.filterEvents(
      category: filter.category,
      query: filter.query,
    ),
  );
});

/// Resolved event details with optional venue and club.
class EventDetails {
  const EventDetails({
    required this.event,
    this.venue,
    this.club,
  });

  final Event event;
  final Venue? venue;
  final Club? club;
}

/// Async event details for the Event Details screen.
final eventDetailsProvider =
    FutureProvider.autoDispose.family<EventDetails?, String>((ref, eventId) {
      final repository = ref.watch(eventRepositoryProvider);
      return _loadEventDetails(repository, eventId);
    });

Future<EventDetails?> _loadEventDetails(
  EventRepository repository,
  String eventId,
) async {
  final Event? event = await repository.fetchEventById(eventId);
  if (event == null) {
    return null;
  }
  final Venue? venue = await repository.fetchVenueById(event.venueId);
  final Club? club = await repository.fetchClubById(event.clubId);
  return EventDetails(event: event, venue: venue, club: club);
}
