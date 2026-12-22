import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/core/router/app_router.dart';
import 'package:campus_events_clubs/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/events/data/in_memory_event_repository.dart';
import 'package:campus_events_clubs/features/tickets/data/drift_ticket_repository.dart';
import 'package:campus_events_clubs/features/tickets/data/local/app_database.dart';
import 'package:campus_events_clubs/main.dart';

import '../../helpers/fake_preferences_store.dart';

Widget _app({
  required LocalDatabase database,
  required FakePreferencesStore preferences,
}) {
  return ProviderScope(
    overrides: [
      preferencesStoreProvider.overrideWithValue(preferences),
      authRepositoryProvider.overrideWithValue(InMemoryAuthRepository()),
      eventRepositoryProvider.overrideWithValue(InMemoryEventRepository()),
      ticketRepositoryProvider.overrideWithValue(
        DriftTicketRepository(database),
      ),
    ],
    child: const CampusEventsApp(),
  );
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.tap(find.text('Get Started'));
  await tester.pumpAndSettle();

  await tester.enterText(
    find.byKey(const ValueKey<String>('login-email')),
    InMemoryAuthRepository.emailForRole(UserRole.student),
  );
  await tester.enterText(
    find.byKey(const ValueKey<String>('login-password')),
    InMemoryAuthRepository.demoPassword,
  );
  await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('browse -> details -> RSVP -> ticket persists after restart',
      (tester) async {
    final Directory tempDir = Directory.systemTemp.createTempSync(
      'campus_events_flow_',
    );
    final File file = File(p.join(tempDir.path, 'campus_events.sqlite'));
    final FakePreferencesStore preferences = FakePreferencesStore();

    final LocalDatabase firstDb = LocalDatabase(NativeDatabase(file));
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    appRouter.go('/splash');
    await tester.pumpWidget(_app(database: firstDb, preferences: preferences));
    await tester.pumpAndSettle();

    await _signIn(tester);
    expect(find.text('Discover Events'), findsOneWidget);

    // Browse: open the first event and its details.
    await tester.tap(find.text('Flutter and Dart Workshop'));
    await tester.pumpAndSettle();
    expect(find.text('Event Details'), findsOneWidget);

    // RSVP: confirm and get a ticket.
    await tester.ensureVisible(find.text('RSVP for Event'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RSVP for Event'));
    await tester.pumpAndSettle();
    expect(find.text('Complete RSVP'), findsOneWidget);

    await tester.tap(find.text('Complete RSVP'));
    await tester.pumpAndSettle();
    expect(find.text('RSVP Confirmed'), findsOneWidget);
    expect(find.textContaining('Ticket QR:'), findsOneWidget);

    // Ticket list shows the new RSVP.
    await tester.tap(find.text('View My Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('My Tickets'), findsOneWidget);
    expect(find.text('Event: event-1'), findsOneWidget);

    // Restart: unmount the app and open the same database file with a new
    // connection, new repository, and new provider scope.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));

    final LocalDatabase secondDb = LocalDatabase(NativeDatabase(file));

    appRouter.go('/tickets');
    await tester.pumpWidget(_app(database: secondDb, preferences: preferences));
    await tester.pumpAndSettle();

    expect(find.text('Event: event-1'), findsOneWidget);
    expect(find.text('Status: confirmed'), findsOneWidget);

    // Offline tickets screen shows the saved ticket from the database.
    await tester.tap(find.text('View Offline Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('Offline Tickets'), findsOneWidget);
    expect(find.textContaining('QR: CAMPUS-EVT-event-1'), findsOneWidget);

    // Unmount the app, flush drift's stream-cleanup timer, and close both
    // database connections outside the fake async zone.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(() async {
      await firstDb.close();
      await secondDb.close();
    });
  });
}
