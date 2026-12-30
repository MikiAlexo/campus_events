import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/features/organizer/domain/qr_scanner_service.dart';
import 'package:campus_events_clubs/features/organizer/presentation/qr_scanner_providers.dart';
import 'package:campus_events_clubs/features/organizer/presentation/qr_scanner_screen.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/presentation/my_tickets_screen.dart';
import 'package:campus_events_clubs/features/tickets/presentation/offline_tickets_screen.dart';
import 'package:campus_events_clubs/features/tickets/presentation/rsvp_confirmation_screen.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

import '../../helpers/fake_preferences_store.dart';
import '../organizer/fake_qr_scanner_service.dart';
import 'fake_ticket_repository.dart';

const String _userId = defaultTicketUserId;

Registration _registration({
  String id = 'reg-1',
  String eventId = 'event-1',
  String userId = _userId,
}) {
  return Registration(
    id: id,
    userId: userId,
    eventId: eventId,
    registeredAt: DateTime(2026, 12, 1, 10),
    status: RegistrationStatus.confirmed,
  );
}

Ticket _ticket({
  String id = 'ticket-1',
  String registrationId = 'reg-1',
  String qrCodeValue = 'CAMPUS-EVT-event-1-user-student-1-1',
}) {
  return Ticket(
    id: id,
    registrationId: registrationId,
    qrCodeValue: qrCodeValue,
    issuedAt: DateTime(2026, 12, 1, 10, 1),
    status: TicketStatus.valid,
  );
}

Widget _app(ProviderContainer container, Widget home) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(home: home),
  );
}

Widget _hiddenCameraPreview(BuildContext context, ValueChanged<String> onCode) {
  return const SizedBox.shrink();
}

void main() {
  late FakeTicketRepository fakeTickets;
  late ProviderContainer container;

  setUp(() {
    fakeTickets = FakeTicketRepository();
    container = ProviderContainer(
      overrides: [
        ticketRepositoryProvider.overrideWithValue(fakeTickets),
        preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        qrScannerServiceProvider.overrideWithValue(
          FakeQrScannerService(permission: CameraPermissionState.denied),
        ),
        qrCameraPreviewBuilderProvider.overrideWithValue(
          _hiddenCameraPreview,
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await fakeTickets.dispose();
  });

  group('MyTicketsScreen', () {
    testWidgets('shows loading state while registrations load', (tester) async {
      fakeTickets.deferStreams = true;

      await tester.pumpWidget(_app(container, const MyTicketsScreen()));
      await tester.pump();

      expect(find.text('Loading your registrations...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      fakeTickets.releaseStreams();
      await tester.pumpAndSettle();
    });

    testWidgets('shows error state with retry, then empty state',
        (tester) async {
      fakeTickets.watchRegistrationsError = const StorageException(
        'Could not load your registrations.',
      );

      await tester.pumpWidget(_app(container, const MyTicketsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Could not load your registrations'), findsOneWidget);
      expect(find.text('Could not load your registrations.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      fakeTickets.watchRegistrationsError = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No tickets yet'), findsOneWidget);
    });

    testWidgets('shows empty state when the user has no registrations',
        (tester) async {
      await tester.pumpWidget(_app(container, const MyTicketsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('No tickets yet'), findsOneWidget);
      expect(
        find.text('RSVP to an event to see your tickets here.'),
        findsOneWidget,
      );
    });

    testWidgets('lists registrations for the user', (tester) async {
      await tester.pumpWidget(_app(container, const MyTicketsScreen()));
      await tester.pumpAndSettle();

      await fakeTickets.rsvpToEvent(userId: _userId, eventId: 'event-7');
      await tester.pumpAndSettle();

      expect(find.text('Event: event-7'), findsOneWidget);
      expect(find.text('Status: confirmed'), findsOneWidget);
    });
  });

  group('OfflineTicketsScreen', () {
    testWidgets('shows loading state while tickets load', (tester) async {
      fakeTickets.deferStreams = true;

      await tester.pumpWidget(_app(container, const OfflineTicketsScreen()));
      await tester.pump();

      expect(find.text('Loading offline tickets...'), findsOneWidget);

      fakeTickets.releaseStreams();
      await tester.pumpAndSettle();
    });

    testWidgets('shows error state with retry, then empty state',
        (tester) async {
      fakeTickets.watchTicketsError = const StorageException(
        'Could not read saved tickets.',
      );

      await tester.pumpWidget(_app(container, const OfflineTicketsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Could not load offline tickets'), findsOneWidget);
      expect(find.text('Could not read saved tickets.'), findsOneWidget);

      fakeTickets.watchTicketsError = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No offline tickets yet'), findsOneWidget);
    });

    testWidgets('shows empty state when there are no tickets', (tester) async {
      await tester.pumpWidget(_app(container, const OfflineTicketsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('No offline tickets yet'), findsOneWidget);
    });

    testWidgets('lists saved tickets with QR values', (tester) async {
      final FakeTicketRepository seeded = FakeTicketRepository(
        registrations: [_registration()],
        tickets: [_ticket(qrCodeValue: 'QR-ABC-123')],
      );
      final ProviderContainer seededContainer = ProviderContainer(
        overrides: [
          ticketRepositoryProvider.overrideWithValue(seeded),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(() async {
        seededContainer.dispose();
        await seeded.dispose();
      });

      await tester.pumpWidget(
        _app(seededContainer, const OfflineTicketsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ticket ticket-1'), findsOneWidget);
      expect(find.textContaining('QR: QR-ABC-123'), findsOneWidget);
    });
  });

  group('RsvpConfirmationScreen', () {
    testWidgets('confirms RSVP and shows the ticket QR code', (tester) async {
      await tester.pumpWidget(
        _app(container, const RsvpConfirmationScreen(eventId: 'event-3')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Complete RSVP'), findsOneWidget);

      final Completer<void> gate = Completer<void>();
      fakeTickets.rsvpGate = gate;
      await tester.tap(find.text('Complete RSVP'));
      await tester.pump();

      expect(find.text('Saving your RSVP...'), findsOneWidget);

      gate.complete();
      fakeTickets.rsvpGate = null;
      await tester.pumpAndSettle();

      expect(find.text('RSVP Confirmed'), findsOneWidget);
      expect(find.textContaining('Ticket QR:'), findsOneWidget);
      expect(find.text('View My Tickets'), findsOneWidget);
      expect(fakeTickets.rsvpCalls, equals(1));
    });

    testWidgets('shows error state and retries the RSVP', (tester) async {
      fakeTickets.rsvpError = const StorageException(
        'Could not save your RSVP.',
      );

      await tester.pumpWidget(
        _app(container, const RsvpConfirmationScreen(eventId: 'event-3')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Complete RSVP'));
      await tester.pumpAndSettle();

      expect(find.text('Could not save your RSVP'), findsWidgets);
      expect(find.text('Could not save your RSVP.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      fakeTickets.rsvpError = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('View My Tickets'), findsOneWidget);
      expect(fakeTickets.rsvpCalls, equals(2));
    });
  });

  group('QrScannerScreen', () {
    testWidgets('shows empty state for sample tickets', (tester) async {
      await tester.pumpWidget(_app(container, const QrScannerScreen()));
      await tester.pumpAndSettle();

      expect(find.text('No tickets available for check-in.'), findsOneWidget);
    });

    testWidgets('shows loading, then success for a valid QR code',
        (tester) async {
      final FakeTicketRepository seeded = FakeTicketRepository(
        registrations: [_registration()],
        tickets: [_ticket(qrCodeValue: 'QR-VALID')],
      );
      final ProviderContainer seededContainer = ProviderContainer(
        overrides: [
          ticketRepositoryProvider.overrideWithValue(seeded),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
          qrScannerServiceProvider.overrideWithValue(
            FakeQrScannerService(permission: CameraPermissionState.denied),
          ),
          qrCameraPreviewBuilderProvider.overrideWithValue(
            _hiddenCameraPreview,
          ),
        ],
      );
      addTearDown(() async {
        seededContainer.dispose();
        await seeded.dispose();
      });

      await tester.pumpWidget(_app(seededContainer, const QrScannerScreen()));
      await tester.pumpAndSettle();

      expect(find.text('QR: QR-VALID'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('qr-code-input')),
        'QR-VALID',
      );
      final Completer<void> gate = Completer<void>();
      seeded.checkInGate = gate;
      await tester.tap(find.text('Verify Ticket'));
      await tester.pump();

      expect(find.text('Checking ticket...'), findsOneWidget);

      gate.complete();
      seeded.checkInGate = null;
      await tester.pumpAndSettle();

      expect(
        find.text('Ticket checked in! Status: checkedIn'),
        findsOneWidget,
      );
      expect(find.text('QR: QR-VALID'), findsOneWidget);
    });

    testWidgets('shows invalid message for an unknown QR code',
        (tester) async {
      await tester.pumpWidget(_app(container, const QrScannerScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('qr-code-input')),
        'UNKNOWN-CODE',
      );
      await tester.tap(find.text('Verify Ticket'));
      await tester.pumpAndSettle();

      expect(find.text('Invalid ticket QR code'), findsOneWidget);
    });

    testWidgets('shows error state when check-in fails', (tester) async {
      fakeTickets.checkInError = const StorageException(
        'Could not check in the ticket.',
      );

      await tester.pumpWidget(_app(container, const QrScannerScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('qr-code-input')),
        'QR-ANY',
      );
      await tester.tap(find.text('Verify Ticket'));
      await tester.pumpAndSettle();

      expect(find.text('Could not check in the ticket.'), findsOneWidget);
    });

    testWidgets('shows error with retry when sample tickets fail to load',
        (tester) async {
      fakeTickets.watchTicketsError = const StorageException(
        'Could not load your tickets.',
      );

      await tester.pumpWidget(_app(container, const QrScannerScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Could not load sample tickets'), findsOneWidget);
      expect(find.text('Could not load your tickets.'), findsOneWidget);

      fakeTickets.watchTicketsError = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No tickets available for check-in.'), findsOneWidget);
    });
  });
}
