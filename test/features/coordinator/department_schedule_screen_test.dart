import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/coordinator/domain/schedule_repository.dart';
import 'package:campus_events_clubs/features/coordinator/presentation/department_schedule_screen.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';

import '../events/fake_event_repository.dart';

const Venue _venue = Venue(
  id: 'venue-2',
  name: 'Tech Lab',
  building: 'Science Block',
  room: 'S201',
  capacity: 60,
  latitude: 9.0315,
  longitude: 38.7525,
);

Event _event({
  String id = 'event-1',
  String title = 'Flutter and Dart Workshop',
  String venueId = 'venue-2',
  int startHour = 9,
  int endHour = 12,
}) {
  return Event(
    id: id,
    title: title,
    description: 'Event description',
    category: EventCategory.tech,
    startDateTime: DateTime(2026, 12, 5, startHour),
    endDateTime: DateTime(2026, 12, 5, endHour),
    agenda: 'Agenda',
    speakerName: 'Meron Tadesse',
    speakerBio: 'Speaker bio',
    imageUrl: 'https://example.com/image.png',
    participantLimit: 60,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: venueId,
  );
}

class _FakeScheduleRepository implements ScheduleRepository {
  _FakeScheduleRepository({
    this.conflicts = const <VenueConflict>[],
    this.bookings = const <String, List<Event>>{},
    this.conflictError,
    this.bookingError,
    this.deferConflicts = false,
  });

  List<VenueConflict> conflicts;
  Map<String, List<Event>> bookings;
  Object? conflictError;
  Object? bookingError;
  bool deferConflicts;

  int conflictCalls = 0;
  int bookingCalls = 0;
  Completer<void>? _gate;

  void release() {
    if (_gate != null && !_gate!.isCompleted) {
      _gate!.complete();
    }
    _gate = null;
    deferConflicts = false;
  }

  @override
  Future<List<VenueConflict>> findVenueConflicts() async {
    conflictCalls++;
    if (deferConflicts) {
      _gate ??= Completer<void>();
      await _gate!.future;
    }
    if (conflictError != null) {
      throw conflictError!;
    }
    return conflicts;
  }

  @override
  Future<List<Event>> getEventsForVenue(String venueId) async {
    bookingCalls++;
    if (bookingError != null) {
      throw bookingError!;
    }
    return bookings[venueId] ?? const <Event>[];
  }
}

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: DepartmentScheduleScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows loading state while the schedule loads', (tester) async {
    final _FakeScheduleRepository schedule = _FakeScheduleRepository(
      deferConflicts: true,
      bookings: {
        'venue-2': [_event()],
      },
    );
    final FakeEventRepository events = FakeEventRepository(
      venues: const [_venue],
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [
        scheduleRepositoryProvider.overrideWithValue(schedule),
        eventRepositoryProvider.overrideWithValue(events),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await events.dispose();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DepartmentScheduleScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Loading department schedule...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    schedule.release();
    await tester.pumpAndSettle();

    expect(find.text('No venue scheduling conflicts detected.'), findsOneWidget);
    expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
  });

  testWidgets('shows error state with retry, then data', (tester) async {
    final _FakeScheduleRepository schedule = _FakeScheduleRepository(
      conflictError: const NetworkException(
        'Could not reach the schedule service. Make sure the REST server is running.',
      ),
      bookings: {
        'venue-2': [_event()],
      },
    );
    final FakeEventRepository events = FakeEventRepository(
      venues: const [_venue],
      events: [_event()],
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [
        scheduleRepositoryProvider.overrideWithValue(schedule),
        eventRepositoryProvider.overrideWithValue(events),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await events.dispose();
    });

    await _pump(tester, container);

    expect(find.text('Could not load schedule'), findsOneWidget);
    expect(
      find.text(
        'Could not reach the schedule service. Make sure the REST server is running.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);

    schedule.conflictError = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Could not load schedule'), findsNothing);
    expect(find.text('No venue scheduling conflicts detected.'), findsOneWidget);
    expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
  });

  testWidgets('shows empty state when there are no venues or conflicts',
      (tester) async {
    final _FakeScheduleRepository schedule = _FakeScheduleRepository();
    final FakeEventRepository events = FakeEventRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        scheduleRepositoryProvider.overrideWithValue(schedule),
        eventRepositoryProvider.overrideWithValue(events),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await events.dispose();
    });

    await _pump(tester, container);

    expect(
      find.text('No venues or bookings available right now.'),
      findsOneWidget,
    );
  });

  testWidgets('shows conflicts and venue bookings when data loads',
      (tester) async {
    final Event first = _event();
    final Event second = _event(
      id: 'event-2',
      title: 'AI and Machine Learning Seminar',
      startHour: 10,
      endHour: 13,
    );
    final _FakeScheduleRepository schedule = _FakeScheduleRepository(
      conflicts: [
        VenueConflict(venue: _venue, firstEvent: first, secondEvent: second),
      ],
      bookings: {
        'venue-2': [first, second],
      },
    );
    final FakeEventRepository events = FakeEventRepository(
      venues: const [_venue],
      events: [first, second],
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [
        scheduleRepositoryProvider.overrideWithValue(schedule),
        eventRepositoryProvider.overrideWithValue(events),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await events.dispose();
    });

    await _pump(tester, container);

    expect(
      find.text(
        '1 venue conflict(s) detected! Review overlapping bookings below.',
      ),
      findsOneWidget,
    );
    expect(find.text('Scheduling Conflicts'), findsOneWidget);
    expect(
      find.textContaining('Event A: Flutter and Dart Workshop'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Event B: AI and Machine Learning Seminar'),
      findsOneWidget,
    );
    expect(find.text('All Venue Bookings'), findsOneWidget);
    expect(
      find.textContaining('Tech Lab  |  Science Block  |  Capacity: 60'),
      findsOneWidget,
    );
    expect(find.text('AI and Machine Learning Seminar'), findsWidgets);
  });

  testWidgets('shows no-conflict banner and empty bookings message',
      (tester) async {
    final _FakeScheduleRepository schedule = _FakeScheduleRepository(
      bookings: const <String, List<Event>>{},
    );
    final FakeEventRepository events = FakeEventRepository(
      venues: const [_venue],
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [
        scheduleRepositoryProvider.overrideWithValue(schedule),
        eventRepositoryProvider.overrideWithValue(events),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await events.dispose();
    });

    await _pump(tester, container);

    expect(find.text('No venue scheduling conflicts detected.'), findsOneWidget);
    expect(find.text('No events scheduled.'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).tooltip,
      equals('Refresh schedule'),
    );
  });

  testWidgets('shows venue booking error and retries the bookings',
      (tester) async {
    final _FakeScheduleRepository schedule = _FakeScheduleRepository(
      bookingError: const NetworkException(
        'Schedule service returned an error (HTTP 500).',
        statusCode: 500,
      ),
    );
    final FakeEventRepository events = FakeEventRepository(
      venues: const [_venue],
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [
        scheduleRepositoryProvider.overrideWithValue(schedule),
        eventRepositoryProvider.overrideWithValue(events),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await events.dispose();
    });

    await _pump(tester, container);

    expect(
      find.text('Schedule service returned an error (HTTP 500).'),
      findsOneWidget,
    );

    schedule.bookingError = null;
    await tester.tap(
      find.widgetWithText(TextButton, 'Retry'),
    );
    await tester.pumpAndSettle();

    expect(find.text('No events scheduled.'), findsOneWidget);
  });
}
