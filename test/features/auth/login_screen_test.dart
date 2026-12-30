import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/core/preferences/preferences_store.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/auth/presentation/login_screen.dart';

import '../../helpers/fake_preferences_store.dart';
import 'fake_auth_repository.dart';

class _GatedSignInAuthRepository extends FakeAuthRepository {
  Completer<void>? signInGate;

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    final Completer<void>? gate = signInGate;
    if (gate != null) {
      await gate.future;
    }
    return super.signIn(email: email, password: password);
  }
}

Widget _app(ProviderContainer container) {
  final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: '/events',
        builder: (BuildContext context, GoRouterState state) =>
            const Scaffold(body: Text('Events Page')),
      ),
    ],
  );
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  late FakeAuthRepository auth;
  late ProviderContainer container;

  setUp(() {
    auth = FakeAuthRepository();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await auth.dispose();
  });

  group('LoginScreen states', () {
    testWidgets('shows validation errors for empty and invalid input',
        (tester) async {
      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(auth.signInCalls, equals(0));

      await tester.enterText(
        find.byKey(const ValueKey<String>('login-email')),
        'student@university.edu',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('login-password')),
        '123',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(
        find.text('The password must be at least 6 characters.'),
        findsOneWidget,
      );
      expect(auth.signInCalls, equals(0));
    });

    testWidgets('shows the auth error message when sign-in fails',
        (tester) async {
      auth.signInError = const AuthException('Incorrect email or password.');

      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('login-email')),
        'student@university.edu',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('login-password')),
        'password123',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Incorrect email or password.'), findsOneWidget);
      expect(auth.signInCalls, equals(1));
      expect(find.text('Events Page'), findsNothing);
    });

    testWidgets('shows a loading indicator while signing in, then navigates',
        (tester) async {
      final _GatedSignInAuthRepository gated = _GatedSignInAuthRepository();
      final ProviderContainer gatedContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(gated),
          preferencesStoreProvider.overrideWithValue(FakePreferencesStore()),
        ],
      );
      addTearDown(() async {
        gatedContainer.dispose();
        await gated.dispose();
      });

      await tester.pumpWidget(_app(gatedContainer));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('login-email')),
        'student@university.edu',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('login-password')),
        'password123',
      );
      final Completer<void> gate = Completer<void>();
      gated.signInGate = gate;

      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final FilledButton button = tester.widget<FilledButton>(
        find.byType(FilledButton),
      );
      expect(button.onPressed, isNull);

      gate.complete();
      gated.signInGate = null;
      await tester.pumpAndSettle();

      expect(find.text('Events Page'), findsOneWidget);
      expect(gated.signInCalls, equals(1));
    });

    testWidgets('creates an account, validates, and navigates to events',
        (tester) async {
      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('New here? Create an account'));
      await tester.pumpAndSettle();

      expect(find.text('Create Account'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('login-full-name')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('login-email')),
        'new@university.edu',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('login-password')),
        'password123',
      );
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your full name.'), findsOneWidget);
      expect(auth.signUpCalls, equals(0));

      await tester.enterText(
        find.byKey(const ValueKey<String>('login-full-name')),
        'New Student',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('login-programme')),
        'Computer Science',
      );
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Create Account'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(auth.signUpCalls, equals(1));
      expect(find.text('Events Page'), findsOneWidget);
    });
  });
}
