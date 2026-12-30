import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/auth/presentation/auth_providers.dart';
import 'package:campus_events_clubs/features/profile/presentation/settings_providers.dart';

/// User profile, role switcher, and application settings screen.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<User?> userAsync = ref.watch(currentUserProvider);
    final AsyncValue<User?> authAsync = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => _ProfileError(
          message: authErrorMessage(error),
          onRetry: () {
            ref.invalidate(currentUserProvider);
            ref.invalidate(authControllerProvider);
          },
        ),
        data: (User? user) {
          if (user == null) {
            return const _SignInPrompt();
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: _UserProfile(
              user: user,
              isSigningOut: authAsync.isLoading,
              errorMessage: authAsync.hasError
                  ? authErrorMessage(authAsync.error)
                  : null,
              onSignOut: () async {
                final bool ok = await ref
                    .read(authControllerProvider.notifier)
                    .signOut();
                if (ok && context.mounted) {
                  context.go('/login');
                }
              },
            ),
          );
        },
      ),
    );
  }
}

class _ProfileError extends StatelessWidget {
  const _ProfileError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            const Text(
              'Could not load your profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserProfile extends ConsumerWidget {
  const _UserProfile({
    required this.user,
    required this.isSigningOut,
    required this.errorMessage,
    required this.onSignOut,
  });

  final User user;
  final bool isSigningOut;
  final String? errorMessage;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final AppSettings settings = ref.watch(settingsProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: colorScheme.primaryContainer,
            child: Icon(
              _getIconForRole(user.role),
              size: 40,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user.fullName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          _RoleInfoRow(
            icon: Icons.school,
            label: 'Programme',
            value: user.programme,
          ),
          _RoleInfoRow(
            icon: Icons.badge,
            label: 'Role',
            value: user.role.name.toUpperCase(),
          ),
          const Divider(height: 32),
          Text(
            'Application Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ListTile(
            key: const ValueKey<String>('theme-setting'),
            leading: const Icon(Icons.brightness_4),
            title: const Text('Theme'),
            subtitle: Text(_themeModeLabel(settings.themeMode)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              final ThemeMode? selected = await showDialog<ThemeMode>(
                context: context,
                builder: (BuildContext dialogContext) => SimpleDialog(
                  title: const Text('Choose theme'),
                  children: [
                    for (final ThemeMode mode in ThemeMode.values)
                      SimpleDialogOption(
                        key: ValueKey<String>('theme-option-${mode.name}'),
                        onPressed: () => Navigator.of(dialogContext).pop(mode),
                        child: Row(
                          children: [
                            Icon(
                              mode == settings.themeMode
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                            ),
                            const SizedBox(width: 12),
                            Text(_themeModeLabel(mode)),
                          ],
                        ),
                      ),
                  ],
                ),
              );
              if (selected != null) {
                await ref
                    .read(settingsProvider.notifier)
                    .setThemeMode(selected);
              }
            },
          ),
          SwitchListTile(
            key: const ValueKey<String>('notifications-setting'),
            secondary: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            value: settings.notificationsEnabled,
            onChanged: (bool value) async {
              await ref
                  .read(settingsProvider.notifier)
                  .setNotificationsEnabled(value);
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text('Department Schedule Overview'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => context.push('/coordinator/schedule'),
          ),
          const Divider(height: 32),
          if (errorMessage != null) ...[
            Text(
              errorMessage!,
              style: TextStyle(color: colorScheme.error),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSigningOut ? null : onSignOut,
              icon: isSigningOut
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout),
              label: const Text('Sign Out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  IconData _getIconForRole(UserRole role) {
    switch (role) {
      case UserRole.student:
        return Icons.school;
      case UserRole.organizer:
        return Icons.person;
      case UserRole.coordinator:
        return Icons.badge;
    }
  }
}

class _RoleInfoRow extends StatelessWidget {
  const _RoleInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Please sign in to view your profile'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/login'),
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
  }
}
