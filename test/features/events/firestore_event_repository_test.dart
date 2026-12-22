import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/data/firestore_data_source.dart';
import 'package:campus_events_clubs/features/events/data/firestore_event_mapper.dart';
import 'package:campus_events_clubs/features/events/data/firestore_event_repository.dart';
import 'package:campus_events_clubs/features/events/domain/club.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';

class FakeFirestoreDataSource implements FirestoreDataSource {
  final Map<String, Map<String, Map<String, dynamic>>> collections =
      <String, Map<String, Map<String, dynamic>>>{};
  final Map<String, StreamController<List<Map<String, dynamic>>>> controllers =
      <String, StreamController<List<Map<String, dynamic>>>>{};

  Object? watchError;
  Object? fetchError;
  Object? writeError;
  int setCalls = 0;

  StreamController<List<Map<String, dynamic>>> _controllerFor(
    String collection,
  ) {
    return controllers.putIfAbsent(
      collection,
      () => StreamController<List<Map<String, dynamic>>>.broadcast(),
    );
  }

  List<Map<String, dynamic>> _documents(String collection) {
    final Map<String, Map<String, dynamic>> docs =
        collections[collection] ?? <String, Map<String, dynamic>>{};
    return docs.entries
        .map(
          (MapEntry<String, Map<String, dynamic>> entry) =>
              <String, dynamic>{...entry.value, 'id': entry.key},
        )
        .toList();
  }

  void putDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) {
    collections.putIfAbsent(collection, () => <String, Map<String, dynamic>>{});
    collections[collection]![id] = Map<String, dynamic>.of(data);
    if (controllers.containsKey(collection)) {
      _controllerFor(collection).add(_documents(collection));
    }
  }

  void emit(String collection) {
    _controllerFor(collection).add(_documents(collection));
  }

  @override
  Stream<List<Map<String, dynamic>>> watchCollection(String collection) async* {
    if (watchError != null) {
      throw watchError!;
    }
    yield _documents(collection);
    yield* _controllerFor(collection).stream;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCollection(String collection) async {
    if (fetchError != null) {
      throw fetchError!;
    }
    return _documents(collection);
  }

  @override
  Future<Map<String, dynamic>?> fetchDocument(
    String collection,
    String id,
  ) async {
    if (fetchError != null) {
      throw fetchError!;
    }
    final Map<String, dynamic>? data = collections[collection]?[id];
    if (data == null) {
      return null;
    }
    return <String, dynamic>{...data, 'id': id};
  }

  @override
  Future<void> setDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    setCalls++;
    if (writeError != null) {
      throw writeError!;
    }
    putDocument(collection, id, data);
  }

  Future<void> dispose() async {
    for (final StreamController<List<Map<String, dynamic>>> controller
        in controllers.values) {
      await controller.close();
    }
  }
}

Event _event({
  String id = 'event-1',
  String title = 'Flutter Workshop',
  EventCategory category = EventCategory.tech,
  DateTime? start,
}) {
  final DateTime startDate = start ?? DateTime(2026, 12, 5, 9);
  return Event(
    id: id,
    title: title,
    description: '$title description',
    category: category,
    startDateTime: startDate,
    endDateTime: startDate.add(const Duration(hours: 3)),
    agenda: 'Intro and workshop',
    speakerName: 'Meron Tadesse',
    speakerBio: 'Senior Flutter developer',
    imageUrl: 'https://example.com/image.png',
    participantLimit: 60,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: 'venue-2',
  );
}

Club _club({String id = 'club-1', String name = 'Tech Innovators Club'}) {
  return Club(
    id: id,
    name: name,
    description: 'Exploring software and hardware.',
    organizerId: 'user-organizer-1',
  );
}

void main() {
  late FakeFirestoreDataSource dataSource;
  late FirestoreEventRepository repository;

  setUp(() {
    dataSource = FakeFirestoreDataSource();
    repository = FirestoreEventRepository(dataSource: dataSource);
  });

  tearDown(() async {
    await dataSource.dispose();
  });

  group('FirestoreEventRepository.watchEvents', () {
    test('maps Firestore documents to sorted events and updates cache',
        () async {
      final Event later = _event(
        id: 'event-2',
        title: 'AI Seminar',
        start: DateTime(2026, 12, 6, 9),
      );
      final Event earlier = _event();
      dataSource.putDocument('events', 'event-2', eventToFirestore(later));
      dataSource.putDocument('events', 'event-1', eventToFirestore(earlier));

      final List<Event> events = await repository.watchEvents().first;

      expect(events.map((Event e) => e.id), equals(['event-1', 'event-2']));
      expect(repository.getEvents(), hasLength(2));
      expect(repository.getEventById('event-1')?.title, equals('Flutter Workshop'));
    });

    test('filters cached events by category and query', () async {
      dataSource.putDocument('events', 'event-1', eventToFirestore(_event()));
      dataSource.putDocument(
        'events',
        'event-2',
        eventToFirestore(
          _event(
            id: 'event-2',
            title: 'Career Fair',
            category: EventCategory.career,
            start: DateTime(2026, 12, 8, 9),
          ),
        ),
      );
      await repository.watchEvents().first;

      expect(
        repository
            .filterEvents(category: EventCategory.career)
            .map((Event e) => e.id),
        equals(['event-2']),
      );
      expect(
        repository.filterEvents(query: 'flutter').map((Event e) => e.id),
        equals(['event-1']),
      );
      expect(repository.filterEvents(query: 'missing'), isEmpty);
    });

    test('maps stream errors into StorageException', () async {
      dataSource.watchError = StateError('permission denied');

      await expectLater(
        repository.watchEvents().first,
        throwsA(
          isA<StorageException>().having(
            (StorageException e) => e.message,
            'message',
            'Could not load events.',
          ),
        ),
      );
    });
  });

  group('FirestoreEventRepository fetches', () {
    test('fetchEvents returns mapped events', () async {
      dataSource.putDocument('events', 'event-1', eventToFirestore(_event()));

      final List<Event> events = await repository.fetchEvents();

      expect(events, hasLength(1));
      expect(events.first.title, equals('Flutter Workshop'));
    });

    test('fetchEvents wraps errors into StorageException', () async {
      dataSource.fetchError = StateError('unavailable');

      await expectLater(
        repository.fetchEvents,
        throwsA(isA<StorageException>()),
      );
    });

    test('fetchEventById returns null when the document is missing', () async {
      expect(await repository.fetchEventById('missing'), isNull);
    });

    test('fetchEventById wraps invalid data into StorageException', () async {
      dataSource.putDocument('events', 'event-1', <String, dynamic>{
        'title': 'Incomplete event',
      });

      await expectLater(
        () => repository.fetchEventById('event-1'),
        throwsA(isA<StorageException>()),
      );
    });

    test('fetchClubs returns mapped clubs and null for unknown ids', () async {
      dataSource.putDocument('clubs', 'club-1', clubToFirestore(_club()));

      final List<Club> clubs = await repository.fetchClubs();
      expect(clubs.single.name, equals('Tech Innovators Club'));
      expect((await repository.fetchClubById('club-1'))?.id, equals('club-1'));
      expect(await repository.fetchClubById('club-missing'), isNull);
    });

    test('fetchClubs wraps errors into StorageException', () async {
      dataSource.fetchError = StateError('offline');

      await expectLater(
        repository.fetchClubs,
        throwsA(
          isA<StorageException>().having(
            (StorageException e) => e.message,
            'message',
            'Could not load clubs.',
          ),
        ),
      );
    });
  });

  group('FirestoreEventRepository writes', () {
    test('createEvent writes to Firestore and updates cache', () async {
      final Event event = _event();

      final Event created = await repository.createEvent(event);

      expect(created.id, equals('event-1'));
      expect(dataSource.setCalls, equals(1));
      expect(
        dataSource.collections['events']?['event-1']?['title'],
        equals('Flutter Workshop'),
      );
      expect(repository.getEvents(), hasLength(1));
    });

    test('createEvent wraps errors into StorageException', () async {
      dataSource.writeError = StateError('write denied');

      await expectLater(
        () => repository.createEvent(_event()),
        throwsA(
          isA<StorageException>().having(
            (StorageException e) => e.message,
            'message',
            'Could not create the event.',
          ),
        ),
      );
    });

    test('updateEvent writes changes and updates cache', () async {
      await repository.createEvent(_event());
      final Event updated = _event(title: 'Updated Workshop');

      final Event result = await repository.updateEvent(updated);

      expect(result.title, equals('Updated Workshop'));
      expect(
        dataSource.collections['events']?['event-1']?['title'],
        equals('Updated Workshop'),
      );
      expect(
        repository.getEventById('event-1')?.title,
        equals('Updated Workshop'),
      );
    });

    test('updateEvent wraps errors into StorageException', () async {
      dataSource.writeError = StateError('write denied');

      await expectLater(
        () => repository.updateEvent(_event()),
        throwsA(
          isA<StorageException>().having(
            (StorageException e) => e.message,
            'message',
            'Could not update the event.',
          ),
        ),
      );
    });
  });

  group('FirestoreEventRepository venues', () {
    test('returns static campus venues', () async {
      final venues = await repository.fetchVenues();
      expect(venues, hasLength(4));
      expect((await repository.fetchVenueById('venue-2'))?.name,
          equals('Tech Lab'));
      expect(await repository.fetchVenueById('missing'), isNull);
    });
  });

  group('Firestore event mapper', () {
    test('round-trips an Event through a Firestore map', () {
      final Event original = _event();
      final Map<String, dynamic> map = eventToFirestore(original);
      final Event mapped = eventFromFirestore(map);

      expect(mapped, equals(original));
    });

    test('round-trips a Club through a Firestore map', () {
      final Club original = _club();
      final Map<String, dynamic> map = clubToFirestore(original);
      expect(clubFromFirestore(map), equals(original));
    });

    test('throws FormatException when a required field is missing', () {
      final Map<String, dynamic> map = eventToFirestore(_event())
        ..remove('title');
      expect(() => eventFromFirestore(map), throwsA(isA<FormatException>()));

      final Map<String, dynamic> clubMap = clubToFirestore(_club())
        ..remove('name');
      expect(() => clubFromFirestore(clubMap), throwsA(isA<FormatException>()));
    });

    test('throws FormatException for an unknown category', () {
      final Map<String, dynamic> map = eventToFirestore(_event())
        ..['category'] = 'unknown';
      expect(() => eventFromFirestore(map), throwsA(isA<FormatException>()));
    });
  });
}
