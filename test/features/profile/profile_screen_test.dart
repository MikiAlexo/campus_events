import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/profile/presentation/profile_screen.dart';

import '../../helpers/fake_preferences_store.dart';
import '../auth/fake_auth_repository.dart';

User _student() {
  return User(
    id: 'user-student-1',
    fullName: 'Abebe Kebede',
    email: 'abebe.kebede@university.edu',
    programme: 'Computer Science',
    role: UserRole.student,
    createdAt: DateTime(2026, 1, 1),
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

ProviderContainer _container(FakeAuthRepository auth) {
  return ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
    ],
  );
}

void main() {
  group('ProfileScreen states', () {
    testWidgets('shows loading while the user profile loads', (tester) async {
      final _DeferredAuthRepository auth = _DeferredAuthRepository(
        initialUser: _student(),
      );
      addTearDown(auth.dispose);
      final ProviderContainer container = _container(auth);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ProfileScreen()),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Application Settings'), findsNothing);

      auth.gate.complete();
      await tester.pumpAndSettle();

      expect(find.text('Application Settings'), findsOneWidget);
      expect(find.text('Abebe Kebede'), findsOneWidget);
    });

    testWidgets('shows error state with retry, then profile data',
        (tester) async {
      final _FlakyAuthRepository auth = _FlakyAuthRepository(
        initialUser: _student(),
      );
      addTearDown(auth.dispose);
      final ProviderContainer container = _container(auth);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Could not load your profile'), findsOneWidget);
      expect(find.text('Could not load your account.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      auth.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Could not load your profile'), findsNothing);
      expect(find.text('Application Settings'), findsOneWidget);
    });

    testWidgets('shows sign-in prompt when there is no user', (tester) async {
      final FakeAuthRepository auth = FakeAuthRepository();
      addTearDown(auth.dispose);
      final ProviderContainer container = _container(auth);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Please sign in to view your profile'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('shows profile data for the signed-in user', (tester) async {
      final FakeAuthRepository auth = FakeAuthRepository(
        initialUser: _student(),
      );
      addTearDown(auth.dispose);
      final ProviderContainer container = _container(auth);
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Abebe Kebede'), findsOneWidget);
      expect(find.text('abebe.kebede@university.edu'), findsOneWidget);
      expect(find.text('Computer Science'), findsOneWidget);
      expect(find.text('STUDENT'), findsOneWidget);
      expect(find.text('Application Settings'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);
    });
  });
}
