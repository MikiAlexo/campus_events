import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/core/theme/app_theme.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/coordinator/domain/schedule_repository.dart';
import 'package:campus_events_clubs/features/coordinator/presentation/department_schedule_screen.dart';
import 'package:campus_events_clubs/features/events/domain/club.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';
import 'package:campus_events_clubs/features/events/presentation/event_details_screen.dart';
import 'package:campus_events_clubs/features/events/presentation/home_screen.dart';
import 'package:campus_events_clubs/features/organizer/domain/qr_scanner_service.dart';
import 'package:campus_events_clubs/features/organizer/presentation/organizer_dashboard_screen.dart';
import 'package:campus_events_clubs/features/organizer/presentation/qr_scanner_providers.dart';
import 'package:campus_events_clubs/features/organizer/presentation/qr_scanner_screen.dart';
import 'package:campus_events_clubs/features/profile/presentation/profile_screen.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/presentation/my_tickets_screen.dart';
import 'package:campus_events_clubs/features/tickets/presentation/offline_tickets_screen.dart';
import 'package:campus_events_clubs/features/tickets/presentation/rsvp_confirmation_screen.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

import '../../helpers/fake_preferences_store.dart';
import '../auth/fake_auth_repository.dart';
import '../events/fake_event_repository.dart';
import '../organizer/fake_qr_scanner_service.dart';
import '../tickets/fake_ticket_repository.dart';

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

Event _event({
  String id = 'event-1',
  String title = 'Flutter and Dart Workshop',
  EventCategory category = EventCategory.tech,
}) {
  return Event(
    id: id,
    title: title,
    description:
        'A hands-on workshop covering Flutter basics and building a small app.',
    category: category,
    startDateTime: DateTime(2026, 12, 5, 9),
    endDateTime: DateTime(2026, 12, 5, 12),
    agenda: '09:00 Intro\n10:00 Widgets\n11:00 Mini app',
    speakerName: 'Meron Tadesse',
    speakerBio: 'Senior Flutter developer at a local fintech company.',
    imageUrl: 'https://example.com/image.png',
    participantLimit: 60,
    organizerId: 'user-organizer-1',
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

Ticket _ticket() {
  return Ticket(
    id: 'ticket-1',
    registrationId: 'reg-1',
    qrCodeValue: 'CAMPUS-EVT-event-1-user-student-1-1',
    issuedAt: DateTime(2026, 12, 1, 10, 1),
    status: TicketStatus.valid,
  );
}

class _FakeScheduleRepository implements ScheduleRepository {
  _FakeScheduleRepository({required this.conflicts, required this.eventsByVenue});

  final List<VenueConflict> conflicts;
  final Map<String, List<Event>> eventsByVenue;

  @override
  Future<List<Event>> getEventsForVenue(String venueId) async {
    return eventsByVenue[venueId] ?? const <Event>[];
  }

  @override
  Future<List<VenueConflict>> findVenueConflicts() async => conflicts;
}

Widget _fakeCameraPreview(BuildContext context, ValueChanged<String> onCode) {
  return const ColoredBox(color: Color(0xFF000000));
}

Widget _app(
  ProviderContainer container,
  Widget home, {
  double textScale = 1.0,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: home,
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  double width,
  ProviderContainer container,
  Widget home, {
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(_app(container, home, textScale: textScale));
  await tester.pumpAndSettle();

  final Object? error = tester.takeException();
  expect(
    error,
    isNull,
    reason:
        '${home.runtimeType} overflowed at $width px with text scale '
        '$textScale: $error',
  );
}

void main() {
  late FakeEventRepository events;
  late FakeTicketRepository tickets;
  late FakeAuthRepository auth;
  late FakeQrScannerService scanner;
  late ProviderContainer container;

  setUp(() {
    final Event first = _event();
    final Event second = _event(
      id: 'event-2',
      title: 'AI and Machine Learning Seminar',
    );
    events = FakeEventRepository(
      events: [first, second],
      clubs: const [_club],
      venues: const [_venue],
    );
    tickets = FakeTicketRepository(
      registrations: [_registration()],
      tickets: [_ticket()],
    );
    auth = FakeAuthRepository(
      initialUser: User(
        id: 'user-organizer-1',
        fullName: 'Nahom Desta',
        email: 'organizer@university.edu',
        programme: 'Computer Science',
        role: UserRole.organizer,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    scanner = FakeQrScannerService(
      permission: CameraPermissionState.granted,
    );
    final _FakeScheduleRepository schedule = _FakeScheduleRepository(
      conflicts: [
        VenueConflict(venue: _venue, firstEvent: first, secondEvent: second),
      ],
      eventsByVenue: {
        'venue-2': [first, second],
      },
    );
    container = ProviderContainer(
      overrides: [
        eventRepositoryProvider.overrideWithValue(events),
        ticketRepositoryProvider.overrideWithValue(tickets),
        authRepositoryProvider.overrideWithValue(auth),
        scheduleRepositoryProvider.overrideWithValue(schedule),
        preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        qrScannerServiceProvider.overrideWithValue(scanner),
        qrCameraPreviewBuilderProvider.overrideWithValue(_fakeCameraPreview),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await events.dispose();
    await tickets.dispose();
    await auth.dispose();
  });

  group('No overflow at 360 px and 900 px width', () {
    for (final double width in <double>[360, 900]) {
      final String label = '${width.toInt()} px';

      testWidgets('HomeScreen with events fits at $label', (tester) async {
        await _pump(tester, width, container, const HomeScreen());
      });

      testWidgets('HomeScreen error state fits at $label', (tester) async {
        events.watchEventsError = const NetworkException(
          'No internet connection. Check your network and try again.',
        );

        await _pump(tester, width, container, const HomeScreen());
      });

      testWidgets('EventDetailsScreen fits at $label', (tester) async {
        await _pump(
          tester,
          width,
          container,
          const EventDetailsScreen(eventId: 'event-1'),
        );
      });

      testWidgets('MyTicketsScreen fits at $label', (tester) async {
        await _pump(tester, width, container, const MyTicketsScreen());
      });

      testWidgets('OfflineTicketsScreen fits at $label', (tester) async {
        await _pump(tester, width, container, const OfflineTicketsScreen());
      });

      testWidgets('RsvpConfirmationScreen fits at $label', (tester) async {
        await _pump(
          tester,
          width,
          container,
          const RsvpConfirmationScreen(eventId: 'event-1'),
        );
      });

      testWidgets('QrScannerScreen with granted camera fits at $label',
          (tester) async {
        await _pump(tester, width, container, const QrScannerScreen());
      });

      testWidgets('QrScannerScreen with blocked camera fits at $label',
          (tester) async {
        scanner.permission = CameraPermissionState.permanentlyDenied;

        await _pump(tester, width, container, const QrScannerScreen());
      });

      testWidgets('OrganizerDashboardScreen fits at $label', (tester) async {
        await _pump(
          tester,
          width,
          container,
          const OrganizerDashboardScreen(),
        );
      });

      testWidgets('DepartmentScheduleScreen fits at $label', (tester) async {
        await _pump(
          tester,
          width,
          container,
          const DepartmentScheduleScreen(),
        );
      });

      testWidgets('ProfileScreen fits at $label', (tester) async {
        await _pump(tester, width, container, const ProfileScreen());
      });
    }
  });

  group('No overflow at 200% text scale and 360 px width', () {
    testWidgets('HomeScreen with events fits at 200% text scale',
        (tester) async {
      await _pump(tester, 360, container, const HomeScreen(), textScale: 2.0);
    });

    testWidgets('QrScannerScreen with granted camera fits at 200% text scale',
        (tester) async {
      await _pump(
        tester,
        360,
        container,
        const QrScannerScreen(),
        textScale: 2.0,
      );
    });

    testWidgets('QrScannerScreen with blocked camera fits at 200% text scale',
        (tester) async {
      scanner.permission = CameraPermissionState.permanentlyDenied;

      await _pump(
        tester,
        360,
        container,
        const QrScannerScreen(),
        textScale: 2.0,
      );
    });
  });
}
