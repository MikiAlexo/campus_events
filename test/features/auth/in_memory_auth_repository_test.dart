import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/data/in_memory_auth_repository.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';

void main() {
  const String studentEmail = 'abebe.kebede@university.edu';
  const String password = 'password123';

  group('InMemoryAuthRepository sign-in', () {
    test('signs in a seeded user and keeps the current user', () async {
      final InMemoryAuthRepository repository = InMemoryAuthRepository();

      final User user = await repository.signIn(
        email: '  $studentEmail ',
        password: password,
      );

      expect(user.role, equals(UserRole.student));
      expect(repository.getCurrentUser()?.id, equals(user.id));
    });

    test('rejects a wrong password', () async {
      final InMemoryAuthRepository repository = InMemoryAuthRepository();

      await expectLater(
        repository.signIn(email: studentEmail, password: 'wrong-password'),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.message,
            'message',
            'Incorrect email or password.',
          ),
        ),
      );
      expect(repository.getCurrentUser(), isNull);
    });

    test('rejects an unknown email', () async {
      final InMemoryAuthRepository repository = InMemoryAuthRepository();

      await expectLater(
        repository.signIn(email: 'nobody@university.edu', password: password),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('InMemoryAuthRepository sign-up', () {
    test('creates a new account and signs the user in', () async {
      final InMemoryAuthRepository repository = InMemoryAuthRepository();

      final User user = await repository.signUp(
        email: ' New.Student@University.edu ',
        password: 'secret1',
        fullName: ' New Student ',
        programme: ' Physics ',
        role: UserRole.student,
      );

      expect(user.email, equals('new.student@university.edu'));
      expect(user.fullName, equals('New Student'));
      expect(user.programme, equals('Physics'));
      expect(repository.getCurrentUser()?.email, equals(user.email));
    });

    test('rejects a duplicate email', () async {
      final InMemoryAuthRepository repository = InMemoryAuthRepository();

      await expectLater(
        repository.signUp(
          email: studentEmail,
          password: password,
          fullName: 'Copy Cat',
          programme: 'Physics',
          role: UserRole.student,
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.message,
            'message',
            contains('already exists'),
          ),
        ),
      );
    });

    test('rejects a weak password', () async {
      final InMemoryAuthRepository repository = InMemoryAuthRepository();

      await expectLater(
        repository.signUp(
          email: 'weak@university.edu',
          password: '123',
          fullName: 'Weak Password',
          programme: 'Physics',
          role: UserRole.student,
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.message,
            'message',
            contains('too weak'),
          ),
        ),
      );
      expect(repository.getCurrentUser(), isNull);
    });
  });

  group('InMemoryAuthRepository session stream', () {
    test('emits sign-in, sign-up, and sign-out changes', () async {
      final InMemoryAuthRepository repository = InMemoryAuthRepository();
      final List<User?> emissions = <User?>[];
      final subscription = repository.watchCurrentUser().listen(emissions.add);
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      expect(emissions, equals([null]));

      await repository.signIn(email: studentEmail, password: password);
      await pumpEventQueue();
      expect(emissions.last?.email, equals(studentEmail));

      await repository.signOut();
      await pumpEventQueue();
      expect(emissions.last, isNull);
      expect(repository.getCurrentUser(), isNull);
    });
  });
}
