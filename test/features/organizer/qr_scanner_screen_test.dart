import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/core/theme/app_theme.dart';
import 'package:campus_events_clubs/features/organizer/domain/qr_scanner_service.dart';
import 'package:campus_events_clubs/features/organizer/presentation/qr_scanner_providers.dart';
import 'package:campus_events_clubs/features/organizer/presentation/qr_scanner_screen.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

import '../../helpers/fake_preferences_store.dart';
import '../tickets/fake_ticket_repository.dart';
import 'fake_qr_scanner_service.dart';

Registration _registration() {
  return Registration(
    id: 'reg-1',
    userId: defaultTicketUserId,
    eventId: 'event-1',
    registeredAt: DateTime(2026, 12, 1, 10),
    status: RegistrationStatus.confirmed,
  );
}

Ticket _ticket({String qrCodeValue = 'QR-VALID'}) {
  return Ticket(
    id: 'ticket-1',
    registrationId: 'reg-1',
    qrCodeValue: qrCodeValue,
    issuedAt: DateTime(2026, 12, 1, 10, 1),
    status: TicketStatus.valid,
  );
}

Widget _fakeCameraPreview(BuildContext context, ValueChanged<String> onCode) {
  return Center(
    child: FilledButton(
      key: const ValueKey<String>('simulate-scan'),
      onPressed: () => onCode('QR-VALID'),
      child: const Text('Simulate Scan'),
    ),
  );
}

Widget _app(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(theme: AppTheme.lightTheme, home: const QrScannerScreen()),
  );
}

ProviderContainer _container({
  required FakeQrScannerService scanner,
  required FakeTicketRepository tickets,
}) {
  return ProviderContainer(
    overrides: [
      ticketRepositoryProvider.overrideWithValue(tickets),
      preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
      qrScannerServiceProvider.overrideWithValue(scanner),
      qrCameraPreviewBuilderProvider.overrideWithValue(_fakeCameraPreview),
    ],
  );
}

void main() {
  group('QrScannerScreen permission outcomes', () {
    testWidgets('granted shows the camera preview and manual entry',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.granted,
      );
      final FakeTicketRepository tickets = FakeTicketRepository();
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('qr-permission-granted')),
          findsOneWidget);
      expect(find.byKey(const ValueKey<String>('simulate-scan')),
          findsOneWidget);
      expect(
        find.text('Point the camera at a ticket QR code.'),
        findsOneWidget,
      );
      expect(find.text('Camera permission needed'), findsNothing);
      expect(find.text('Camera permission blocked'), findsNothing);
      expect(find.text('Camera access restricted'), findsNothing);
      expect(find.text('Enter Ticket QR Code:'), findsOneWidget);
      expect(find.text('Verify Ticket'), findsOneWidget);
    });

    testWidgets('shows a loading state while the permission check runs',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.granted,
      );
      final Completer<void> gate = Completer<void>();
      scanner.checkGate = gate;
      final FakeTicketRepository tickets = FakeTicketRepository();
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pump();

      expect(
        find.byKey(const ValueKey<String>('qr-permission-loading')),
        findsOneWidget,
      );
      expect(find.text('Checking camera permission...'), findsOneWidget);

      gate.complete();
      scanner.checkGate = null;
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('qr-permission-granted')),
          findsOneWidget);
      expect(find.text('Checking camera permission...'), findsNothing);
    });

    testWidgets('granted scans a QR code from the camera preview',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.granted,
      );
      final FakeTicketRepository tickets = FakeTicketRepository(
        registrations: [_registration()],
        tickets: [_ticket()],
      );
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('simulate-scan')));
      await tester.pumpAndSettle();

      expect(tickets.checkInCalls, equals(1));
      expect(
        find.text('Ticket checked in! Status: checkedIn'),
        findsOneWidget,
      );
      final TextField field = tester.widget<TextField>(
        find.byKey(const ValueKey<String>('qr-code-input')),
      );
      expect(field.controller?.text, equals('QR-VALID'));
    });

    testWidgets('denied shows a distinct message and requests permission',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.denied,
        requestResult: CameraPermissionState.granted,
      );
      final FakeTicketRepository tickets = FakeTicketRepository();
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('qr-permission-denied')),
          findsOneWidget);
      expect(find.text('Camera permission needed'), findsOneWidget);
      expect(find.text('Allow Camera'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('simulate-scan')), findsNothing);
      expect(find.text('Enter Ticket QR Code:'), findsOneWidget);

      await tester.tap(find.text('Allow Camera'));
      await tester.pumpAndSettle();

      expect(scanner.requestCalls, equals(1));
      expect(find.text('Camera permission needed'), findsNothing);
      expect(find.byKey(const ValueKey<String>('simulate-scan')),
          findsOneWidget);
    });

    testWidgets('denied stays denied when the request is denied again',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.denied,
        requestResult: CameraPermissionState.denied,
      );
      final FakeTicketRepository tickets = FakeTicketRepository();
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Allow Camera'));
      await tester.pumpAndSettle();

      expect(scanner.requestCalls, equals(1));
      expect(find.text('Camera permission needed'), findsOneWidget);
      expect(find.text('Allow Camera'), findsOneWidget);
    });

    testWidgets(
        'permanentlyDenied shows an Open Settings prompt and opens settings',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.permanentlyDenied,
      );
      final FakeTicketRepository tickets = FakeTicketRepository();
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('qr-permission-permanently-denied')),
        findsOneWidget,
      );
      expect(find.text('Camera permission blocked'), findsOneWidget);
      expect(find.text('Open Settings'), findsOneWidget);
      expect(find.text('Allow Camera'), findsNothing);
      expect(find.text('Enter Ticket QR Code:'), findsOneWidget);

      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      expect(scanner.openSettingsCalls, equals(1));
      expect(scanner.requestCalls, equals(0));
    });

    testWidgets('permanentlyDenied shows a message when settings cannot open',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.permanentlyDenied,
        openSettingsResult: false,
      );
      final FakeTicketRepository tickets = FakeTicketRepository();
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Could not open app settings.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'restricted shows a distinct message and manual entry still works',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.restricted,
      );
      final FakeTicketRepository tickets = FakeTicketRepository(
        registrations: [_registration()],
        tickets: [_ticket()],
      );
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('qr-permission-restricted')),
          findsOneWidget);
      expect(find.text('Camera access restricted'), findsOneWidget);
      expect(find.text('Allow Camera'), findsNothing);
      expect(find.text('Open Settings'), findsNothing);
      expect(find.byKey(const ValueKey<String>('simulate-scan')), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey<String>('qr-code-input')),
        'QR-VALID',
      );
      await tester.tap(find.text('Verify Ticket'));
      await tester.pumpAndSettle();

      expect(
        find.text('Ticket checked in! Status: checkedIn'),
        findsOneWidget,
      );
    });

    testWidgets(
        'permission check failure shows fallback message and manual entry',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.granted,
        checkError: Exception('permission channel failed'),
      );
      final FakeTicketRepository tickets = FakeTicketRepository(
        registrations: [_registration()],
        tickets: [_ticket()],
      );
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('qr-permission-error')),
          findsOneWidget);
      expect(find.text('Camera permission not available'), findsOneWidget);
      expect(
        find.text('Could not check camera permission. Use manual QR entry.'),
        findsOneWidget,
      );

      scanner.checkError = null;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('simulate-scan')),
          findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('qr-code-input')),
        'QR-VALID',
      );
      await tester.tap(find.text('Verify Ticket'));
      await tester.pumpAndSettle();

      expect(
        find.text('Ticket checked in! Status: checkedIn'),
        findsOneWidget,
      );
    });

    testWidgets('empty manual input shows a message instead of checking in',
        (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.denied,
      );
      final FakeTicketRepository tickets = FakeTicketRepository();
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Verify Ticket'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a ticket QR code to verify.'), findsOneWidget);
      expect(tickets.checkInCalls, equals(0));
    });

    testWidgets('re-checks permission when the app resumes', (tester) async {
      final FakeQrScannerService scanner = FakeQrScannerService(
        permission: CameraPermissionState.denied,
      );
      final FakeTicketRepository tickets = FakeTicketRepository();
      final ProviderContainer container = _container(
        scanner: scanner,
        tickets: tickets,
      );
      addTearDown(() async {
        container.dispose();
        await tickets.dispose();
      });

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      expect(find.text('Camera permission needed'), findsOneWidget);
      final int initialChecks = scanner.checkCalls;

      scanner.permission = CameraPermissionState.granted;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(scanner.checkCalls, greaterThan(initialChecks));
      expect(find.byKey(const ValueKey<String>('simulate-scan')),
          findsOneWidget);
      expect(find.text('Camera permission needed'), findsNothing);
    });
  });
}
