import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/data/user_mapper.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';

/// Maps a Firebase Auth error code to a short, user-facing message.
String authErrorMessageForCode(String code) {
  switch (code) {
    case 'invalid-email':
      return 'The email address is not valid.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return 'Incorrect email or password.';
    case 'email-already-in-use':
      return 'An account with this email already exists.';
    case 'weak-password':
      return 'The password is too weak. Use at least 6 characters.';
    case 'operation-not-allowed':
      return 'Email and password sign-in is not enabled.';
    case 'too-many-requests':
      return 'Too many attempts. Please try again later.';
    case 'network-request-failed':
      return 'Network error. Check your connection and try again.';
    default:
      return 'Authentication failed. Please try again.';
  }
}

/// Converts a [fb.FirebaseAuthException] into the app's [AuthException].
AuthException mapFirebaseAuthException(fb.FirebaseAuthException error) {
  return AuthException(authErrorMessageForCode(error.code), cause: error);
}

/// Thin wrapper over Firebase Auth so the repository is testable with a fake.
abstract interface class AuthGateway {
  String? get currentUid;
  String? get currentEmail;
  Stream<String?> authStateChanges();
  Future<String> createUserWithEmailAndPassword({
    required String email,
    required String password,
  });
  Future<String> signInWithEmailAndPassword({
    required String email,
    required String password,
  });
  Future<void> updateDisplayName(String displayName);
  Future<void> signOut();
}

/// Firebase Auth implementation of [AuthGateway].
class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway(this._auth);

  final fb.FirebaseAuth _auth;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Stream<String?> authStateChanges() {
    return _auth.authStateChanges().map((fb.User? user) => user?.uid);
  }

  @override
  Future<String> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final fb.UserCredential credential = await _auth
          .createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
      final fb.User? user = credential.user;
      if (user == null) {
        throw const AuthException(
          'Could not create your account. Please try again.',
        );
      }
      return user.uid;
    } on fb.FirebaseAuthException catch (error) {
      throw mapFirebaseAuthException(error);
    }
  }

  @override
  Future<String> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final fb.UserCredential credential = await _auth
          .signInWithEmailAndPassword(
            email: email,
            password: password,
          );
      final fb.User? user = credential.user;
      if (user == null) {
        throw const AuthException('Could not sign in. Please try again.');
      }
      return user.uid;
    } on fb.FirebaseAuthException catch (error) {
      throw mapFirebaseAuthException(error);
    }
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    try {
      final fb.User? user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(displayName);
      }
    } on fb.FirebaseAuthException catch (error) {
      throw mapFirebaseAuthException(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on fb.FirebaseAuthException catch (error) {
      throw mapFirebaseAuthException(error);
    }
  }
}

/// Stores and loads the app profile that belongs to an auth account.
abstract interface class UserProfileStore {
  Future<User?> fetchUser(String uid);
  Future<void> saveUser(User user);
}

/// Firestore-backed [UserProfileStore] using the `users` collection.
class FirestoreUserProfileStore implements UserProfileStore {
  FirestoreUserProfileStore(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<User?> fetchUser(String uid) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      if (!snapshot.exists) {
        return null;
      }
      final Map<String, dynamic> data =
          Map<String, dynamic>.of(snapshot.data() ?? <String, dynamic>{});
      data['id'] = snapshot.id;
      return userFromFirestore(data);
    } on FirebaseException catch (error) {
      throw StorageException('Could not load your profile.', cause: error);
    } on FormatException catch (error) {
      throw StorageException('Your profile data is not valid.', cause: error);
    }
  }

  @override
  Future<void> saveUser(User user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .set(userToFirestore(user), SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw StorageException('Could not save your profile.', cause: error);
    }
  }
}
