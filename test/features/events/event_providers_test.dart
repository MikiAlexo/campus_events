import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/events/domain/club.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';
import 'package:campus_events_clubs/features/events/presentation/event_providers.dart';
import 'package:campus_events_clubs/features/organizer/presentation/create_edit_event_providers.dart';

import '../../helpers/fake_preferences_store.dart';
import '../auth/fake_auth_repository.dart';
import 'fake_event_repository.dart';

Event _event({
  String id = 'event-1',
  String title = 'Flutter Workshop',
  EventCategory category = EventCategory.tech,
  String organizerId = 'user-organizer-1',
}) {
  return Event(
    id: id,
    title: title,
    description: '$title description',
    category: category,
    startDateTime: DateTime(2026, 12, 5, 9),
    endDateTime: DateTime(2026, 12, 5, 12),
    agenda: 'Agenda',
    speakerName: 'Meron Tadesse',
    speakerBio: 'Speaker bio',
    imageUrl: 'https://example.com/image.png',
    participantLimit: 60,
    organizerId: organizerId,
    clubId: 'club-1',
    venueId: 'venue-2',
  );
}

const Venue _venue = Venue(
  id: 'venue-2',
  name: 'Tech Lab',
  building: 'Science Block',
  room: 'S201',
  capacity: 60,
  latitude: 9.0315,
  longitude: 38.7525,
);

const Club _club = Club(
  id: 'club-1',
  name: 'Tech Innovators Club',
  description: 'Tech club',
  organizerId: 'user-organizer-1',
);

void main() {
  late FakeEventRepository fakeEvents;
  late ProviderContainer container;

  setUp(() {
    fakeEvents = FakeEventRepository(
      events: [
        _event(),
        _event(
          id: 'event-2',
          title: 'Career Fair',
          category: EventCategory.career,
        ),
      ],
      clubs: const [_club],
      venues: const [_venue],
    );
    container = ProviderContainer(
      overrides: [
        eventRepositoryProvider.overrideWithValue(fakeEvents),
        preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await fakeEvents.dispose();
  });

  group('Event list providers', () {
    test('eventsProvider emits events and filteredEventsProvider filters',
        () async {
      container.listen(eventsProvider, (_, _) {});
      await container.read(eventsProvider.future);

      expect(container.read(eventsProvider).value, hasLength(2));

      container
          .read(eventFilterProvider.notifier)
          .setCategory(EventCategory.career);
      expect(
        container
            .read(filteredEventsProvider)
            .value
            ?.map((Event e) => e.id),
        equals(['event-2']),
      );

      container.read(eventFilterProvider.notifier).setCategory(null);
      container.read(eventFilterProvider.notifier).setQuery('flutter');
      expect(
        container
            .read(filteredEventsProvider)
            .value
            ?.map((Event e) => e.id),
        equals(['event-1']),
      );
    });

    test('eventsProvider exposes error state when stream fails', () async {
      fakeEvents.watchEventsError = const StorageException(
        'Could not load events.',
      );
      final subscription = container.listen(eventsProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      final AsyncValue<List<Event>> state = container.read(eventsProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<StorageException>());
      subscription.close();
    });
  });

  group('eventDetailsProvider', () {
    test('resolves event with venue and club', () async {
      final EventDetails? details = await container.read(
        eventDetailsProvider('event-1').future,
      );

      expect(details, isNotNull);
      expect(details!.event.title, equals('Flutter Workshop'));
      expect(details.venue?.name, equals('Tech Lab'));
      expect(details.club?.name, equals('Tech Innovators Club'));
    });

    test('returns null for a missing event', () async {
      final EventDetails? details = await container.read(
        eventDetailsProvider('missing').future,
      );
      expect(details, isNull);
    });

    test('throws repository error for the error state', () async {
      fakeEvents.fetchEventError = const StorageException(
        'Could not load the event.',
      );
      final provider = eventDetailsProvider('event-1');
      final subscription = container.listen(provider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      final AsyncValue<EventDetails?> state = container.read(provider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<StorageException>());
      subscription.close();
    });
  });

  group('eventEditorProvider', () {
    test('creates a new event on submit success', () async {
      final containerWithAuth = ProviderContainer(
        overrides: [
          eventRepositoryProvider.overrideWithValue(fakeEvents),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              initialUser: User(
                id: 'user-organizer-1',
                fullName: 'Organizer',
                email: 'organizer@university.edu',
                programme: 'Business',
                role: UserRole.organizer,
                createdAt: DateTime(2026, 1, 1),
              ),
            ),
          ),
        ],
      );
      addTearDown(containerWithAuth.dispose);

      final provider = eventEditorProvider(null);
      await containerWithAuth.read(provider.future);
      final EventEditorController controller = containerWithAuth.read(
        provider.notifier,
      );
      controller
        ..setTitle('New Event')
        ..setDescription('Description')
        ..setParticipantLimit('25');

      final bool saved = await controller.submit();

      expect(saved, isTrue);
      expect(containerWithAuth.read(provider).value?.saveError, isNull);
      expect(fakeEvents.createCalls, equals(1));
      expect(fakeEvents.getEvents().last.title, equals('New Event'));
      expect(fakeEvents.getEvents().last.participantLimit, equals(25));
    });

    test('sets saveError on submit failure', () async {
      fakeEvents.createError = const StorageException(
        'Could not create the event.',
      );
      final provider = eventEditorProvider(null);
      await container.read(provider.future);
      final EventEditorController controller = container.read(provider.notifier);
      controller.setTitle('New Event');

      final bool saved = await controller.submit();

      expect(saved, isFalse);
      expect(
        container.read(provider).value?.saveError,
        equals('Could not create the event.'),
      );
      expect(container.read(provider).value?.isSaving, isFalse);
    });

    test('loads an existing event and updates it on submit', () async {
      final provider = eventEditorProvider('event-1');
      final EventFormState initial = await container.read(provider.future);

      expect(initial.isEditing, isTrue);
      expect(initial.title, equals('Flutter Workshop'));

      final EventEditorController controller = container.read(provider.notifier);
      controller.setTitle('Updated Workshop');
      final bool saved = await controller.submit();

      expect(saved, isTrue);
      expect(fakeEvents.updateCalls, equals(1));
      expect(
        fakeEvents.getEventById('event-1')?.title,
        equals('Updated Workshop'),
      );
    });

    test('reports notFound for a missing event', () async {
      final EventFormState state = await container.read(
        eventEditorProvider('missing').future,
      );
      expect(state.notFound, isTrue);
    });

    test('throws repository error when loading the event fails', () async {
      fakeEvents.fetchEventError = const StorageException(
        'Could not load the event.',
      );
      final provider = eventEditorProvider('event-1');
      final subscription = container.listen(provider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      final AsyncValue<EventFormState> state = container.read(provider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<StorageException>());
      subscription.close();
    });
  });
}
