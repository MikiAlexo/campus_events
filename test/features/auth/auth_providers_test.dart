import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/auth/presentation/auth_providers.dart';

import 'fake_auth_repository.dart';

void main() {
  group('AuthController', () {
    late FakeAuthRepository fakeAuth;
    late ProviderContainer container;

    setUp(() {
      fakeAuth = FakeAuthRepository();
      container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeAuth)],
      );
    });

    tearDown(() async {
      container.dispose();
      await fakeAuth.dispose();
    });

    test('signIn success updates state and current user stream', () async {
      container.listen(currentUserProvider, (_, _) {});

      final bool ok = await container
          .read(authControllerProvider.notifier)
          .signIn(email: 'abebe@university.edu', password: 'password123');

      expect(ok, isTrue);
      expect(fakeAuth.signInCalls, equals(1));
      expect(container.read(authControllerProvider).hasError, isFalse);
      expect(
        container.read(authControllerProvider).value?.email,
        equals('abebe@university.edu'),
      );

      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(currentUserProvider).value?.email,
        equals('abebe@university.edu'),
      );
    });

    test('signIn failure exposes AuthException message', () async {
      fakeAuth.signInError = const AuthException('Incorrect email or password.');

      final bool ok = await container
          .read(authControllerProvider.notifier)
          .signIn(email: 'abebe@university.edu', password: 'wrong-password');

      expect(ok, isFalse);
      final AsyncValue<User?> state = container.read(authControllerProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<AuthException>());
      expect(authErrorMessage(state.error), equals('Incorrect email or password.'));
    });

    test('signUp success stores returned user', () async {
      final bool ok = await container
          .read(authControllerProvider.notifier)
          .signUp(
            email: 'new@university.edu',
            password: 'password123',
            fullName: 'New Student',
            programme: 'Computer Science',
            role: UserRole.organizer,
          );

      expect(ok, isTrue);
      expect(fakeAuth.signUpCalls, equals(1));
      final User? user = container.read(authControllerProvider).value;
      expect(user?.fullName, equals('New Student'));
      expect(user?.role, equals(UserRole.organizer));
    });

    test('signUp failure exposes AuthException message', () async {
      fakeAuth.signUpError = const AuthException(
        'An account with this email already exists.',
      );

      final bool ok = await container
          .read(authControllerProvider.notifier)
          .signUp(
            email: 'existing@university.edu',
            password: 'password123',
            fullName: 'Existing User',
            programme: 'Computer Science',
            role: UserRole.student,
          );

      expect(ok, isFalse);
      final AsyncValue<User?> state = container.read(authControllerProvider);
      expect(state.hasError, isTrue);
      expect(
        authErrorMessage(state.error),
        equals('An account with this email already exists.'),
      );
    });

    test('signOut success clears the user', () async {
      await container
          .read(authControllerProvider.notifier)
          .signIn(email: 'abebe@university.edu', password: 'password123');

      final bool ok = await container
          .read(authControllerProvider.notifier)
          .signOut();

      expect(ok, isTrue);
      expect(fakeAuth.signOutCalls, equals(1));
      expect(container.read(authControllerProvider).value, isNull);
      expect(container.read(authControllerProvider).hasError, isFalse);
    });

    test('signOut failure exposes error state', () async {
      fakeAuth.signOutError = const AuthException('Could not sign out.');

      final bool ok = await container
          .read(authControllerProvider.notifier)
          .signOut();

      expect(ok, isFalse);
      final AsyncValue<User?> state = container.read(authControllerProvider);
      expect(state.hasError, isTrue);
      expect(authErrorMessage(state.error), equals('Could not sign out.'));
    });
  });

  group('LoginFormState validation', () {
    test('rejects empty email, short password, and missing sign-up fields', () {
      expect(const LoginFormState().validationError, isNotNull);
      expect(
        const LoginFormState(
          email: 'abebe@university.edu',
          password: '12345',
        ).validationError,
        equals('The password must be at least 6 characters.'),
      );
      expect(
        const LoginFormState(
          email: 'abebe@university.edu',
          password: 'password123',
          isSignUp: true,
        ).validationError,
        equals('Enter your full name.'),
      );
    });

    test('accepts a valid login and sign-up form', () {
      expect(
        const LoginFormState(
          email: 'abebe@university.edu',
          password: 'password123',
        ).validationError,
        isNull,
      );
      expect(
        const LoginFormState(
          email: 'abebe@university.edu',
          password: 'password123',
          fullName: 'Abebe Kebede',
          programme: 'Computer Science',
          isSignUp: true,
        ).validationError,
        isNull,
      );
    });
  });
}
