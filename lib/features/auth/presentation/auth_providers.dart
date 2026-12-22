import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';

/// Live signed-in user stream from the active auth repository.
final currentUserProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).watchCurrentUser();
});

/// Handles sign-in, sign-up, and sign-out actions with loading and error state.
final authControllerProvider = AsyncNotifierProvider<AuthController, User?>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<User?> {
  @override
  FutureOr<User?> build() {
    return ref.watch(authRepositoryProvider).getCurrentUser();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) {
    return _run(
      () => ref
          .read(authRepositoryProvider)
          .signIn(email: email, password: password),
    );
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String programme,
    required UserRole role,
  }) {
    return _run(
      () => ref
          .read(authRepositoryProvider)
          .signUp(
            email: email,
            password: password,
            fullName: fullName,
            programme: programme,
            role: role,
          ),
    );
  }

  Future<bool> signOut() {
    return _run(() async {
      await ref.read(authRepositoryProvider).signOut();
      return null;
    });
  }

  Future<bool> _run(Future<User?> Function() action) async {
    state = const AsyncLoading<User?>();
    final AsyncValue<User?> result = await AsyncValue.guard<User?>(action);
    state = result;
    return !result.hasError;
  }
}

/// Converts any thrown error into a short message for the UI.
String authErrorMessage(Object? error) {
  if (error is AppException) {
    return error.message;
  }
  return 'Something went wrong. Please try again.';
}

/// Form state for the login / registration screen.
class LoginFormState {
  const LoginFormState({
    this.email = '',
    this.password = '',
    this.fullName = '',
    this.programme = '',
    this.role = UserRole.student,
    this.isSignUp = false,
  });

  final String email;
  final String password;
  final String fullName;
  final String programme;
  final UserRole role;
  final bool isSignUp;

  String? get validationError {
    if (email.trim().isEmpty || !email.contains('@')) {
      return 'Enter a valid email address.';
    }
    if (password.length < 6) {
      return 'The password must be at least 6 characters.';
    }
    if (isSignUp && fullName.trim().isEmpty) {
      return 'Enter your full name.';
    }
    if (isSignUp && programme.trim().isEmpty) {
      return 'Enter your programme.';
    }
    return null;
  }

  LoginFormState copyWith({
    String? email,
    String? password,
    String? fullName,
    String? programme,
    UserRole? role,
    bool? isSignUp,
  }) {
    return LoginFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      programme: programme ?? this.programme,
      role: role ?? this.role,
      isSignUp: isSignUp ?? this.isSignUp,
    );
  }
}

final loginFormProvider =
    NotifierProvider.autoDispose<LoginFormNotifier, LoginFormState>(
      LoginFormNotifier.new,
    );

class LoginFormNotifier extends Notifier<LoginFormState> {
  @override
  LoginFormState build() => const LoginFormState();

  void setEmail(String value) => state = state.copyWith(email: value);
  void setPassword(String value) => state = state.copyWith(password: value);
  void setFullName(String value) => state = state.copyWith(fullName: value);
  void setProgramme(String value) => state = state.copyWith(programme: value);
  void setRole(UserRole value) => state = state.copyWith(role: value);
  void toggleMode() => state = state.copyWith(isSignUp: !state.isSignUp);
}
