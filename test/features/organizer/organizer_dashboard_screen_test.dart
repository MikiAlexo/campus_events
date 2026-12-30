import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/organizer/presentation/organizer_dashboard_screen.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

import '../../helpers/fake_preferences_store.dart';
import '../auth/fake_auth_repository.dart';
import '../events/fake_event_repository.dart';
import '../tickets/fake_ticket_repository.dart';

User _organizer() {
  return User(
    id: 'user-organizer-1',
    fullName: 'Sara Tesfaye',
    email: 'sara.tesfaye@university.edu',
    programme: 'Business Administration',
    role: UserRole.organizer,
    createdAt: DateTime(2026, 1, 1),
  );
}

Event _event({
  String id = 'event-1',
  String title = 'Flutter and Dart Workshop',
  String organizerId = 'user-organizer-1',
}) {
  return Event(
    id: id,
    title: title,
    description: 'Event description',
    category: EventCategory.tech,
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

Registration _registration() {
  return Registration(
    id: 'reg-1',
    userId: defaultTicketUserId,
    eventId: 'event-1',
    registeredAt: DateTime(2026, 12, 1, 10),
    status: RegistrationStatus.confirmed,
  );
}

class _FlakyAuthRepository extends FakeAuthRepository {
  _FlakyAuthRepository({super.initialUser});

  bool fail = true;

  @override
  Stream<User?> watchCurrentUser() async* {
    if (fail) {
      throw const AuthException('Could not load your account.');
    }
    yield getCurrentUser();
  }
}

class _DeferredAuthRepository extends FakeAuthRepository {
  _DeferredAuthRepository({super.initialUser});

  final Completer<void> gate = Completer<void>();

  @override
  Stream<User?> watchCurrentUser() async* {
    await gate.future;
    yield getCurrentUser();
  }
}

ProviderContainer _container({
  required FakeAuthRepository auth,
  required FakeEventRepository events,
  required FakeTicketRepository tickets,
}) {
  return ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      eventRepositoryProvider.overrideWithValue(events),
      ticketRepositoryProvider.overrideWithValue(tickets),
      preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
    ],
  );
}

Future<void> _pump(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: OrganizerDashboardScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late FakeEventRepository events;
  late FakeTicketRepository tickets;
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    events = FakeEventRepository();
    tickets = FakeTicketRepository();
    auth = FakeAuthRepository(initialUser: _organizer());
    container = _container(auth: auth, events: events, tickets: tickets);
  });

  tearDown(() async {
    container.dispose();
    await events.dispose();
    await tickets.dispose();
    await auth.dispose();
  });

  group('OrganizerDashboardScreen states', () {
    testWidgets('shows loading state while events load', (tester) async {
      events.deferWatchEvents = true;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: OrganizerDashboardScreen()),
        ),
      );
      await tester.pump();

      expect(find.text('Loading your events...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      events.emitEvents([_event()]);
      await tester.pumpAndSettle();

      expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
    });

    testWidgets('shows error state with retry, then empty state',
        (tester) async {
      events.watchEventsError = const StorageException(
        'Could not load events.',
      );

      await _pump(tester, container);

      expect(find.text('Could not load events'), findsOneWidget);
      expect(find.text('Could not load events.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      events.watchEventsError = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No events yet. Create your first event.'), findsOneWidget);
      expect(find.text('Sample Registrations: 0'), findsOneWidget);
    });

    testWidgets('shows empty state when the organizer has no events',
        (tester) async {
      await _pump(tester, container);

      expect(find.text('No events yet. Create your first event.'), findsOneWidget);
      expect(find.text('Sample Registrations: 0'), findsOneWidget);
      expect(find.text('Edit First Event'), findsNothing);
      expect(find.text('Create New Event'), findsOneWidget);
      expect(find.text('Scan Attendee Tickets'), findsOneWidget);
    });

    testWidgets('shows only the organizer events and registration count',
        (tester) async {
      events = FakeEventRepository(
        events: [
          _event(),
          _event(id: 'event-2', title: 'Other Organizer Event', organizerId: 'user-other'),
        ],
      );
      tickets = FakeTicketRepository(registrations: [_registration()]);
      auth = FakeAuthRepository(initialUser: _organizer());
      container = _container(auth: auth, events: events, tickets: tickets);
      addTearDown(() async {
        container.dispose();
        await events.dispose();
        await tickets.dispose();
        await auth.dispose();
      });

      await _pump(tester, container);

      expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
      expect(find.text('Other Organizer Event'), findsNothing);
      expect(find.text('Sample Registrations: 1'), findsOneWidget);
      expect(find.text('Edit First Event'), findsOneWidget);
    });

    testWidgets('shows the sign-in prompt when the user is null',
        (tester) async {
      auth = FakeAuthRepository();
      container = _container(auth: auth, events: events, tickets: tickets);
      addTearDown(() async {
        container.dispose();
        await events.dispose();
        await tickets.dispose();
        await auth.dispose();
      });

      await _pump(tester, container);

      expect(find.text('Sign in as an organizer'), findsOneWidget);
      expect(find.text('Sign in to manage your events.'), findsOneWidget);
    });

    testWidgets('shows user error state and retries', (tester) async {
      final _FlakyAuthRepository flaky = _FlakyAuthRepository(
        initialUser: _organizer(),
      );
      container = _container(auth: flaky, events: events, tickets: tickets);
      addTearDown(() async {
        container.dispose();
        await events.dispose();
        await tickets.dispose();
        await flaky.dispose();
      });

      await _pump(tester, container);

      expect(find.text('Could not load your account'), findsOneWidget);
      expect(find.text('Could not load your account.'), findsOneWidget);

      flaky.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Your Events'), findsOneWidget);
    });

    testWidgets('shows loading while the user profile loads', (tester) async {
      final _DeferredAuthRepository deferred = _DeferredAuthRepository(
        initialUser: _organizer(),
      );
      container = _container(auth: deferred, events: events, tickets: tickets);
      addTearDown(() async {
        container.dispose();
        await events.dispose();
        await tickets.dispose();
        await deferred.dispose();
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: OrganizerDashboardScreen()),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Your Events'), findsNothing);

      deferred.gate.complete();
      await tester.pumpAndSettle();

      expect(find.text('Your Events'), findsOneWidget);
    });
  });
}
