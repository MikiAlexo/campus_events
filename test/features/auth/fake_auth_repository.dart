import 'dart:async';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/domain/auth_repository.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';

/// Test double for [AuthRepository] with controllable success and failures.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({User? initialUser}) : _currentUser = initialUser;

  User? _currentUser;
  final StreamController<User?> _controller =
      StreamController<User?>.broadcast();

  AuthException? signInError;
  AuthException? signUpError;
  AuthException? signOutError;
  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;

  @override
  User? getCurrentUser() => _currentUser;

  @override
  Stream<User?> watchCurrentUser() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (signInError != null) {
      throw signInError!;
    }
    final User user = _userFor(email);
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<User> signUp({
    required String email,
    required String password,
    required String fullName,
    required String programme,
    required UserRole role,
  }) async {
    signUpCalls++;
    if (signUpError != null) {
      throw signUpError!;
    }
    final User user = User(
      id: 'user-new',
      fullName: fullName,
      email: email,
      programme: programme,
      role: role,
      createdAt: DateTime(2026, 1, 1),
    );
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (signOutError != null) {
      throw signOutError!;
    }
    _currentUser = null;
    _controller.add(null);
  }

  User _userFor(String email) {
    return User(
      id: 'user-signed-in',
      fullName: 'Signed In User',
      email: email,
      programme: 'Computer Science',
      role: UserRole.student,
      createdAt: DateTime(2026, 1, 1),
    );
  }

  Future<void> dispose() => _controller.close();
}
