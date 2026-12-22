import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/auth/presentation/auth_providers.dart';

/// Login and registration screen backed by the auth providers.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LoginFormState form = ref.watch(loginFormProvider);
    final AsyncValue<User?> authAsync = ref.watch(authControllerProvider);

    final String? message =
        form.validationError ??
        (authAsync.hasError ? authErrorMessage(authAsync.error) : null);

    Future<void> submit() async {
      final LoginFormState current = ref.read(loginFormProvider);
      if (current.validationError != null) {
        return;
      }
      final AuthController controller = ref.read(
        authControllerProvider.notifier,
      );
      final bool success;
      if (current.isSignUp) {
        success = await controller.signUp(
          email: current.email.trim(),
          password: current.password,
          fullName: current.fullName.trim(),
          programme: current.programme.trim(),
          role: current.role,
        );
      } else {
        success = await controller.signIn(
          email: current.email.trim(),
          password: current.password,
        );
      }
      if (success && context.mounted) {
        context.go('/events');
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(form.isSignUp ? 'Create Account' : 'Sign In'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (form.isSignUp) ...[
                TextFormField(
                  key: const ValueKey<String>('login-full-name'),
                  initialValue: form.fullName,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                  ),
                  onChanged: ref.read(loginFormProvider.notifier).setFullName,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey<String>('login-programme'),
                  initialValue: form.programme,
                  decoration: const InputDecoration(
                    labelText: 'Programme',
                  ),
                  onChanged: ref.read(loginFormProvider.notifier).setProgramme,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<UserRole>(
                  initialValue: form.role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: UserRole.values
                      .map(
                        (UserRole role) => DropdownMenuItem<UserRole>(
                          value: role,
                          child: Text(_roleLabel(role)),
                        ),
                      )
                      .toList(),
                  onChanged: (UserRole? value) {
                    if (value != null) {
                      ref.read(loginFormProvider.notifier).setRole(value);
                    }
                  },
                ),
                const SizedBox(height: 8),
              ],
              TextFormField(
                key: const ValueKey<String>('login-email'),
                initialValue: form.email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                onChanged: ref.read(loginFormProvider.notifier).setEmail,
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey<String>('login-password'),
                initialValue: form.password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                onChanged: ref.read(loginFormProvider.notifier).setPassword,
              ),
              const SizedBox(height: 16),
              if (message != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          message,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton(
                onPressed: authAsync.isLoading ? null : submit,
                child: authAsync.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(form.isSignUp ? 'Create Account' : 'Sign In'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: authAsync.isLoading
                    ? null
                    : ref.read(loginFormProvider.notifier).toggleMode,
                child: Text(
                  form.isSignUp
                      ? 'Already have an account? Sign In'
                      : 'New here? Create an account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _roleLabel(UserRole role) {
  switch (role) {
    case UserRole.student:
      return 'Student';
    case UserRole.organizer:
      return 'Organizer';
    case UserRole.coordinator:
      return 'Coordinator';
  }
}
