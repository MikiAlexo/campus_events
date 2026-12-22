import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/presentation/event_providers.dart';
import 'package:campus_events_clubs/features/events/presentation/home_screen.dart';
import 'package:campus_events_clubs/features/profile/presentation/profile_screen.dart';
import 'package:campus_events_clubs/features/profile/presentation/settings_providers.dart';

import '../../helpers/fake_preferences_store.dart';
import '../auth/fake_auth_repository.dart';
import '../events/fake_event_repository.dart';

Event _event(String id, String title, EventCategory category) {
  return Event(
    id: id,
    title: title,
    description: '$title description',
    category: category,
    startDateTime: DateTime(2026, 12, 5, 9),
    endDateTime: DateTime(2026, 12, 5, 12),
    agenda: 'Agenda',
    speakerName: 'Speaker',
    speakerBio: 'Bio',
    imageUrl: 'https://example.com/image.png',
    participantLimit: 60,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: 'venue-2',
  );
}

void main() {
  group('Home category filter persistence', () {
    test('saves the selected category and loads it in a new container',
        () async {
      final FakePreferencesStore store = FakePreferencesStore();

      final ProviderContainer first = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );
      first.listen(eventFilterProvider, (_, _) {});
      expect(first.read(eventFilterProvider).category, isNull);

      first.read(eventFilterProvider.notifier).setCategory(EventCategory.career);
      await Future<void>.delayed(Duration.zero);
      expect(store.getString(homeCategoryFilterKey), equals('career'));
      first.dispose();

      final ProviderContainer second = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );
      addTearDown(second.dispose);
      second.listen(eventFilterProvider, (_, _) {});
      expect(second.read(eventFilterProvider).category, equals(EventCategory.career));
    });

    test('clearing the category saves an empty value', () async {
      final FakePreferencesStore store = FakePreferencesStore(
        strings: {homeCategoryFilterKey: 'tech'},
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      container.listen(eventFilterProvider, (_, _) {});
      expect(container.read(eventFilterProvider).category, equals(EventCategory.tech));

      container.read(eventFilterProvider.notifier).setCategory(null);
      await Future<void>.delayed(Duration.zero);

      expect(store.getString(homeCategoryFilterKey), equals(''));
    });

    test('ignores an unknown saved category', () {
      final FakePreferencesStore store = FakePreferencesStore(
        strings: {homeCategoryFilterKey: 'unknown-category'},
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      container.listen(eventFilterProvider, (_, _) {});

      expect(container.read(eventFilterProvider).category, isNull);
    });

    test('keeps the filter in memory when saving fails', () async {
      final FakePreferencesStore store = FakePreferencesStore()
        ..failWrites = true;
      final ProviderContainer container = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      container.listen(eventFilterProvider, (_, _) {});

      container.read(eventFilterProvider.notifier).setCategory(EventCategory.arts);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(eventFilterProvider).category, equals(EventCategory.arts));
    });

    testWidgets('HomeScreen starts with the saved category chip selected',
        (tester) async {
      final FakeEventRepository events = FakeEventRepository(
        events: [
          _event('event-1', 'Flutter Workshop', EventCategory.tech),
          _event('event-2', 'Career Fair', EventCategory.career),
        ],
      );
      addTearDown(events.dispose);
      final FakePreferencesStore store = FakePreferencesStore(
        strings: {homeCategoryFilterKey: 'career'},
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          eventRepositoryProvider.overrideWithValue(events),
          preferencesStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final FilterChip careerChip = tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, 'Career'),
      );
      final FilterChip techChip = tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, 'Tech'),
      );
      expect(careerChip.selected, isTrue);
      expect(techChip.selected, isFalse);
      expect(find.text('Career Fair'), findsOneWidget);
      expect(find.text('Flutter Workshop'), findsNothing);
    });
  });

  group('Profile settings persistence', () {
    test('uses defaults when nothing is saved', () {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(container.dispose);

      final AppSettings settings = container.read(settingsProvider);
      expect(settings.themeMode, equals(ThemeMode.system));
      expect(settings.notificationsEnabled, isTrue);
    });

    test('saves theme mode and notifications, and loads them again', () async {
      final FakePreferencesStore store = FakePreferencesStore();
      final ProviderContainer first = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );

      await first.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);
      await first
          .read(settingsProvider.notifier)
          .setNotificationsEnabled(false);
      first.dispose();

      expect(store.getString(themeModeSettingKey), equals('dark'));
      expect(store.getBool(notificationsSettingKey), isFalse);

      final ProviderContainer second = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );
      addTearDown(second.dispose);

      final AppSettings settings = second.read(settingsProvider);
      expect(settings.themeMode, equals(ThemeMode.dark));
      expect(settings.notificationsEnabled, isFalse);
    });

    test('ignores an unknown saved theme mode', () {
      final FakePreferencesStore store = FakePreferencesStore(
        strings: {themeModeSettingKey: 'sepia'},
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      expect(container.read(settingsProvider).themeMode, equals(ThemeMode.system));
    });

    test('keeps settings in memory when saving fails', () async {
      final FakePreferencesStore store = FakePreferencesStore()
        ..failWrites = true;
      final ProviderContainer container = ProviderContainer(
        overrides: [preferencesStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      await container.read(settingsProvider.notifier).setThemeMode(ThemeMode.light);
      await container
          .read(settingsProvider.notifier)
          .setNotificationsEnabled(false);

      final AppSettings settings = container.read(settingsProvider);
      expect(settings.themeMode, equals(ThemeMode.light));
      expect(settings.notificationsEnabled, isFalse);
    });

    testWidgets('ProfileScreen changes theme and notifications and restores them',
        (tester) async {
      final FakePreferencesStore store = FakePreferencesStore();
      final FakeAuthRepository auth = FakeAuthRepository(
        initialUser: User(
          id: 'user-student-1',
          fullName: 'Abebe Kebede',
          email: 'abebe.kebede@university.edu',
          programme: 'Computer Science',
          role: UserRole.student,
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      addTearDown(auth.dispose);

      Widget app() {
        return ProviderScope(
          overrides: [
            preferencesStoreProvider.overrideWithValue(store),
            authRepositoryProvider.overrideWithValue(auth),
          ],
          child: const MaterialApp(home: ProfileScreen()),
        );
      }

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('System'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('theme-setting')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('theme-option-dark')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dark'), findsOneWidget);
      expect(store.getString(themeModeSettingKey), equals('dark'));

      SwitchListTile notifications = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey<String>('notifications-setting')),
      );
      expect(notifications.value, isTrue);

      await tester.tap(
        find.byKey(const ValueKey<String>('notifications-setting')),
      );
      await tester.pumpAndSettle();

      notifications = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey<String>('notifications-setting')),
      );
      expect(notifications.value, isFalse);
      expect(store.getBool(notificationsSettingKey), isFalse);

      // Simulate an app restart with the same saved preferences.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('Dark'), findsOneWidget);
      notifications = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey<String>('notifications-setting')),
      );
      expect(notifications.value, isFalse);
    });
  });
}
