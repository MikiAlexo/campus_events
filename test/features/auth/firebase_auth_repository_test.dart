import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/data/auth_gateway.dart';
import 'package:campus_events_clubs/features/auth/data/firebase_auth_repository.dart';
import 'package:campus_events_clubs/features/auth/data/user_mapper.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';

class FakeAuthGateway implements AuthGateway {
  @override
  String? currentEmail;
  final StreamController<String?> _controller =
      StreamController<String?>.broadcast();

  AuthException? createError;
  AuthException? signInError;
  AuthException? signOutError;
  Object? unexpectedCreateError;
  String createdUid = 'uid-new';
  int signOutCalls = 0;

  @override
  String? get currentUid => _fieldUid;
  String? _fieldUid;

  @override
  Stream<String?> authStateChanges() async* {
    yield _fieldUid;
    yield* _controller.stream;
  }

  void emitUid(String? uid, {String? email}) {
    _fieldUid = uid;
    currentEmail = email;
    _controller.add(uid);
  }

  void emitError(Object error) {
    _controller.addError(error);
  }

  @override
  Future<String> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (createError != null) {
      throw createError!;
    }
    if (unexpectedCreateError != null) {
      throw unexpectedCreateError!;
    }
    _fieldUid = createdUid;
    currentEmail = email;
    return createdUid;
  }

  @override
  Future<String> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (signInError != null) {
      throw signInError!;
    }
    _fieldUid = 'uid-existing';
    currentEmail = email;
    return 'uid-existing';
  }

  @override
  Future<void> updateDisplayName(String displayName) async {}

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (signOutError != null) {
      throw signOutError!;
    }
    _fieldUid = null;
  }

  Future<void> dispose() => _controller.close();
}

class FakeUserProfileStore implements UserProfileStore {
  final Map<String, User> users = <String, User>{};
  AppException? fetchError;
  AppException? saveError;

  @override
  Future<User?> fetchUser(String uid) async {
    if (fetchError != null) {
      throw fetchError!;
    }
    return users[uid];
  }

  @override
  Future<void> saveUser(User user) async {
    if (saveError != null) {
      throw saveError!;
    }
    users[user.id] = user;
  }
}

User _user({String id = 'uid-existing'}) {
  return User(
    id: id,
    fullName: 'Abebe Kebede',
    email: 'abebe@university.edu',
    programme: 'Computer Science',
    role: UserRole.student,
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  late FakeAuthGateway gateway;
  late FakeUserProfileStore store;
  late FirebaseAuthRepository repository;

  setUp(() {
    gateway = FakeAuthGateway();
    store = FakeUserProfileStore();
    repository = FirebaseAuthRepository(
      gateway: gateway,
      profileStore: store,
    );
  });

  tearDown(() async {
    await gateway.dispose();
  });

  group('FirebaseAuthRepository.signUp', () {
    test('creates the account and saves the profile', () async {
      final User user = await repository.signUp(
        email: 'new@university.edu',
        password: 'password123',
        fullName: 'New Organizer',
        programme: 'Business',
        role: UserRole.organizer,
      );

      expect(user.id, equals('uid-new'));
      expect(user.role, equals(UserRole.organizer));
      expect(store.users['uid-new']?.fullName, equals('New Organizer'));
      expect(repository.getCurrentUser()?.id, equals('uid-new'));
    });

    test('propagates AuthException from the gateway', () async {
      gateway.createError = const AuthException(
        'An account with this email already exists.',
      );

      await expectLater(
        () => repository.signUp(
          email: 'existing@university.edu',
          password: 'password123',
          fullName: 'Existing User',
          programme: 'Business',
          role: UserRole.student,
        ),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.message,
            'message',
            'An account with this email already exists.',
          ),
        ),
      );
      expect(store.users, isEmpty);
    });

    test('wraps unexpected errors into AuthException', () async {
      gateway.unexpectedCreateError = StateError('firebase down');

      await expectLater(
        () => repository.signUp(
          email: 'new@university.edu',
          password: 'password123',
          fullName: 'New Student',
          programme: 'Computer Science',
          role: UserRole.student,
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('propagates profile save StorageException', () async {
      store.saveError = const StorageException('Could not save your profile.');

      await expectLater(
        () => repository.signUp(
          email: 'new@university.edu',
          password: 'password123',
          fullName: 'New Student',
          programme: 'Computer Science',
          role: UserRole.student,
        ),
        throwsA(isA<StorageException>()),
      );
    });
  });

  group('FirebaseAuthRepository.signIn', () {
    test('returns the stored profile on success', () async {
      store.users['uid-existing'] = _user();

      final User user = await repository.signIn(
        email: 'abebe@university.edu',
        password: 'password123',
      );

      expect(user.id, equals('uid-existing'));
      expect(user.fullName, equals('Abebe Kebede'));
      expect(repository.getCurrentUser()?.id, equals('uid-existing'));
    });

    test('creates a fallback profile when Firestore has none', () async {
      final User user = await repository.signIn(
        email: 'new.person@university.edu',
        password: 'password123',
      );

      expect(user.id, equals('uid-existing'));
      expect(user.email, equals('new.person@university.edu'));
      expect(user.fullName, equals('new.person'));
      expect(user.role, equals(UserRole.student));
    });

    test('propagates AuthException on wrong credentials', () async {
      gateway.signInError = const AuthException(
        'Incorrect email or password.',
      );

      await expectLater(
        () => repository.signIn(
          email: 'abebe@university.edu',
          password: 'bad-password',
        ),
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
  });

  group('FirebaseAuthRepository.signOut', () {
    test('clears the current user on success', () async {
      store.users['uid-existing'] = _user();
      await repository.signIn(
        email: 'abebe@university.edu',
        password: 'password123',
      );

      await repository.signOut();

      expect(gateway.signOutCalls, equals(1));
      expect(repository.getCurrentUser(), isNull);
    });

    test('propagates sign-out failure', () async {
      gateway.signOutError = const AuthException('Could not sign out.');

      await expectLater(
        repository.signOut,
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('FirebaseAuthRepository.watchCurrentUser', () {
    test('emits the profile for the signed-in uid and null on sign out',
        () async {
      store.users['uid-existing'] = _user();
      final List<User?> emissions = <User?>[];
      final StreamSubscription<User?> subscription = repository
          .watchCurrentUser()
          .listen(emissions.add);

      await Future<void>.delayed(Duration.zero);
      gateway.emitUid('uid-existing', email: 'abebe@university.edu');
      await Future<void>.delayed(Duration.zero);
      gateway.emitUid(null);
      await Future<void>.delayed(Duration.zero);

      expect(emissions, hasLength(3));
      expect(emissions[0], isNull);
      expect(emissions[1]?.id, equals('uid-existing'));
      expect(emissions[2], isNull);
      await subscription.cancel();
    });

    test('wraps stream errors into AuthException', () async {
      final List<Object> errors = <Object>[];
      final StreamSubscription<User?> subscription = repository
          .watchCurrentUser()
          .listen((_) {}, onError: errors.add);

      await Future<void>.delayed(Duration.zero);
      gateway.emitError(StateError('stream broke'));
      await Future<void>.delayed(Duration.zero);

      expect(errors, hasLength(1));
      expect(errors.first, isA<AuthException>());
      await subscription.cancel();
    });
  });

  group('User mapper', () {
    test('round-trips User through Firestore map', () {
      final User original = _user();
      final Map<String, dynamic> map = userToFirestore(original);
      final User mapped = userFromFirestore(map);

      expect(mapped, equals(original));
    });

    test('throws FormatException when role is missing', () {
      final Map<String, dynamic> map = userToFirestore(_user())
        ..remove('role');

      expect(() => userFromFirestore(map), throwsA(isA<FormatException>()));
    });
  });

  group('authErrorMessageForCode', () {
    test('maps known Firebase Auth codes to readable messages', () {
      expect(
        authErrorMessageForCode('wrong-password'),
        equals('Incorrect email or password.'),
      );
      expect(
        authErrorMessageForCode('email-already-in-use'),
        equals('An account with this email already exists.'),
      );
      expect(
        authErrorMessageForCode('weak-password'),
        equals('The password is too weak. Use at least 6 characters.'),
      );
      expect(
        authErrorMessageForCode('some-unknown-code'),
        equals('Authentication failed. Please try again.'),
      );
    });

    test('Firestore Timestamp maps to DateTime', () {
      final User original = _user();
      final Map<String, dynamic> map = userToFirestore(original);
      expect(map['createdAt'], isA<Timestamp>());
      expect(userFromFirestore(map).createdAt, equals(original.createdAt));
    });
  });
}
