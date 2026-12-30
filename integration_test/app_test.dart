import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/core/router/app_router.dart';
import 'package:campus_events_clubs/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/events/data/in_memory_event_repository.dart';
import 'package:campus_events_clubs/features/tickets/data/drift_ticket_repository.dart';
import 'package:campus_events_clubs/features/tickets/data/local/app_database.dart';
import 'package:campus_events_clubs/main.dart';

class _TestPreferencesStore implements PreferencesStore {
  final Map<String, String> _strings = <String, String>{};
  final Map<String, bool> _bools = <String, bool>{};

  @override
  String? getString(String key) => _strings[key];

  @override
  Future<bool> setString(String key, String value) async {
    _strings[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _bools[key];

  @override
  Future<bool> setBool(String key, bool value) async {
    _bools[key] = value;
    return true;
  }
}

Widget _app({required LocalDatabase database}) {
  return ProviderScope(
    overrides: [
      preferencesStoreProvider.overrideWithValue(_TestPreferencesStore()),
      authRepositoryProvider.overrideWithValue(InMemoryAuthRepository()),
      eventRepositoryProvider.overrideWithValue(InMemoryEventRepository()),
      ticketRepositoryProvider.overrideWithValue(
        DriftTicketRepository(database),
      ),
    ],
    child: const CampusEventsApp(),
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
      'browse and filter -> details -> RSVP -> offline tickets',
      (WidgetTester tester) async {
    final LocalDatabase database = LocalDatabase.memory();
    addTearDown(() async {
      await database.close();
    });

    appRouter.go('/splash');
    await tester.pumpWidget(_app(database: database));
    await tester.pumpAndSettle();

    // Splash -> Login.
    expect(find.text('Campus Events & Clubs'), findsOneWidget);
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
    expect(find.text('Discover Events'), findsOneWidget);

    // Browse: search, clear, and filter by category.
    await tester.enterText(
      find.byKey(const ValueKey<String>('event-search')),
      'Chess',
    );
    await tester.pumpAndSettle();
    expect(find.text('Chess Championship'), findsOneWidget);
    expect(find.text('Flutter and Dart Workshop'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter and Dart Workshop'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Tech'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter and Dart Workshop'), findsOneWidget);
    expect(find.text('Chess Championship'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();

    // Open event details.
    await tester.tap(find.text('Flutter and Dart Workshop'));
    await tester.pumpAndSettle();
    expect(find.text('Event Details'), findsOneWidget);
    expect(find.text('Tech Lab (Science Block, Room S201)'), findsOneWidget);

    // RSVP and get the digital ticket.
    await tester.ensureVisible(find.text('RSVP for Event'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RSVP for Event'));
    await tester.pumpAndSettle();
    expect(find.text('Complete RSVP'), findsOneWidget);

    await tester.tap(find.text('Complete RSVP'));
    await tester.pumpAndSettle();
    expect(find.text('RSVP Confirmed'), findsOneWidget);
    expect(find.textContaining('Ticket QR:'), findsOneWidget);

    // My Tickets shows the new registration.
    await tester.tap(find.text('View My Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('My Tickets'), findsOneWidget);
    expect(find.text('Event: event-1'), findsOneWidget);

    // Offline tickets show the saved QR code.
    await tester.tap(find.text('View Offline Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('Offline Tickets'), findsOneWidget);
    expect(find.textContaining('QR: CAMPUS-EVT-event-1'), findsOneWidget);

    // Unmount the app so the drift streams stop before the database closes.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
