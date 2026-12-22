import 'package:campus_events_clubs/features/auth/domain/user.dart';

/// Contract for authentication and the current user session.
abstract interface class AuthRepository {
  /// Returns the last known signed-in user, if any.
  User? getCurrentUser();

  /// Emits the signed-in user, or `null` when signed out.
  Stream<User?> watchCurrentUser();

  /// Creates a new email/password account and signs the user in.
  Future<User> signUp({
    required String email,
    required String password,
    required String fullName,
    required String programme,
    required UserRole role,
  });

  /// Signs in an existing user with email and password.
  Future<User> signIn({
    required String email,
    required String password,
  });

  /// Signs the current user out.
  Future<void> signOut();
}
