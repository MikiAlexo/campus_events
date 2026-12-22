import 'dart:async';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/domain/auth_repository.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';

/// In-memory auth repository used for tests and demo flows without Firebase.
class InMemoryAuthRepository implements AuthRepository {
  /// Password shared by the seeded demo users.
  static const String demoPassword = 'password123';

  InMemoryAuthRepository() {
    _passwords[emailForRole(UserRole.student)] = demoPassword;
    _passwords[emailForRole(UserRole.organizer)] = demoPassword;
    _passwords[emailForRole(UserRole.coordinator)] = demoPassword;
  }

  final List<User> _users = [
    User(
      id: 'user-student-1',
      fullName: 'Abebe Kebede',
      email: 'abebe.kebede@university.edu',
      programme: 'Computer Science',
      role: UserRole.student,
      createdAt: DateTime(2024, 9, 1),
    ),
    User(
      id: 'user-organizer-1',
      fullName: 'Sara Tesfaye',
      email: 'sara.tesfaye@university.edu',
      programme: 'Business Administration',
      role: UserRole.organizer,
      createdAt: DateTime(2024, 9, 1),
    ),
    User(
      id: 'user-coordinator-1',
      fullName: 'Dr. Yohannes Alemu',
      email: 'y.alemu@university.edu',
      programme: 'Department Coordination',
      role: UserRole.coordinator,
      createdAt: DateTime(2023, 1, 15),
    ),
  ];

  final Map<String, String> _passwords = <String, String>{};
  final StreamController<User?> _authChanges =
      StreamController<User?>.broadcast();

  User? _currentUser;

  /// Returns the demo email for the requested role.
  static String emailForRole(UserRole role) {
    switch (role) {
      case UserRole.student:
        return 'abebe.kebede@university.edu';
      case UserRole.organizer:
        return 'sara.tesfaye@university.edu';
      case UserRole.coordinator:
        return 'y.alemu@university.edu';
    }
  }

  @override
  User? getCurrentUser() {
    return _currentUser;
  }

  @override
  Stream<User?> watchCurrentUser() async* {
    yield _currentUser;
    yield* _authChanges.stream;
  }

  @override
  Future<User> signUp({
    required String email,
    required String password,
    required String fullName,
    required String programme,
    required UserRole role,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    final bool exists = _users.any(
      (User user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (exists) {
      throw const AuthException('An account with this email already exists.');
    }
    if (password.length < 6) {
      throw const AuthException(
        'The password is too weak. Use at least 6 characters.',
      );
    }
    final User user = User(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      programme: programme.trim(),
      role: role,
      createdAt: DateTime.now(),
    );
    _users.add(user);
    _passwords[normalizedEmail] = password;
    _currentUser = user;
    _authChanges.add(user);
    return user;
  }

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    final int index = _users.indexWhere(
      (User user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (index == -1 || _passwords[normalizedEmail] != password) {
      throw const AuthException('Incorrect email or password.');
    }
    final User user = _users[index];
    _currentUser = user;
    _authChanges.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _authChanges.add(null);
  }
}
