import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/data/auth_gateway.dart';
import 'package:campus_events_clubs/features/auth/domain/auth_repository.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';

/// Firebase Auth + Firestore profile implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    AuthGateway? gateway,
    UserProfileStore? profileStore,
  }) : _gateway = gateway ?? FirebaseAuthGateway(fb.FirebaseAuth.instance),
       _profileStore =
           profileStore ?? FirestoreUserProfileStore(FirebaseFirestore.instance);

  final AuthGateway _gateway;
  final UserProfileStore _profileStore;

  User? _currentUser;

  @override
  User? getCurrentUser() {
    return _currentUser;
  }

  @override
  Stream<User?> watchCurrentUser() {
    final Stream<User?> source = _gateway.authStateChanges().asyncMap(
      _resolveUser,
    );
    return source.transform(
      StreamTransformer<User?, User?>.fromHandlers(
        handleData: (User? user, EventSink<User?> sink) => sink.add(user),
        handleError: (
          Object error,
          StackTrace stackTrace,
          EventSink<User?> sink,
        ) {
          sink.addError(
            _toAuthException(error, 'Could not load your account.'),
            stackTrace,
          );
        },
      ),
    );
  }

  @override
  Future<User> signUp({
    required String email,
    required String password,
    required String fullName,
    required String programme,
    required UserRole role,
  }) async {
    try {
      final String uid = await _gateway.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _gateway.updateDisplayName(fullName);
      final User user = User(
        id: uid,
        fullName: fullName,
        email: email,
        programme: programme,
        role: role,
        createdAt: DateTime.now(),
      );
      await _profileStore.saveUser(user);
      _currentUser = user;
      return user;
    } on AppException {
      rethrow;
    } catch (error) {
      throw AuthException(
        'Could not create your account. Please try again.',
        cause: error,
      );
    }
  }

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final String uid = await _gateway.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = await _profileStore.fetchUser(uid);
      if (user == null) {
        final String resolvedEmail = email.isNotEmpty
            ? email
            : (_gateway.currentEmail ?? '');
        final String fallbackName = resolvedEmail.isNotEmpty
            ? resolvedEmail.split('@').first
            : 'Campus User';
        user = User(
          id: uid,
          fullName: fallbackName,
          email: resolvedEmail,
          programme: 'Not specified',
          role: UserRole.student,
          createdAt: DateTime.now(),
        );
      }
      _currentUser = user;
      return user;
    } on AppException {
      rethrow;
    } catch (error) {
      throw AuthException('Could not sign in. Please try again.', cause: error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _gateway.signOut();
      _currentUser = null;
    } on AppException {
      rethrow;
    } catch (error) {
      throw AuthException(
        'Could not sign out. Please try again.',
        cause: error,
      );
    }
  }

  Future<User?> _resolveUser(String? uid) async {
    if (uid == null) {
      _currentUser = null;
      return null;
    }
    User? profile;
    try {
      profile = await _profileStore.fetchUser(uid);
    } on AppException {
      rethrow;
    } catch (error) {
      throw AuthException('Could not load your profile.', cause: error);
    }
    if (profile == null) {
      final String email = _gateway.currentEmail ?? '';
      final String fullName = email.isNotEmpty
          ? email.split('@').first
          : 'Campus User';
      profile = User(
        id: uid,
        fullName: fullName,
        email: email,
        programme: 'Not specified',
        role: UserRole.student,
        createdAt: DateTime.now(),
      );
    }
    _currentUser = profile;
    return profile;
  }

  AuthException _toAuthException(Object error, String fallbackMessage) {
    if (error is AppException) {
      return error is AuthException
          ? error
          : AuthException(error.message, cause: error.cause ?? error);
    }
    return AuthException(fallbackMessage, cause: error);
  }
}
