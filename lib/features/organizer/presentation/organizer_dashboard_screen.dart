import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/domain/user.dart';
import 'package:campus_events_clubs/features/auth/presentation/auth_providers.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/presentation/event_providers.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

/// Dashboard for club organizers to manage published events and check-ins.
class OrganizerDashboardScreen extends ConsumerWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<User?> userAsync = ref.watch(currentUserProvider);
    final AsyncValue<List<Event>> eventsAsync = ref.watch(eventsProvider);
    final AsyncValue<List<Registration>> registrationsAsync = ref.watch(
      registrationsProvider(defaultTicketUserId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Organizer Dashboard')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => _DashboardMessage(
          icon: Icons.cloud_off,
          title: 'Could not load your account',
          message: authErrorMessage(error),
          onRetry: () => ref.invalidate(currentUserProvider),
        ),
        data: (User? user) {
          if (user == null) {
            return const _DashboardMessage(
              icon: Icons.lock_outline,
              title: 'Sign in as an organizer',
              message: 'Sign in to manage your events.',
            );
          }
          return eventsAsync.when(
            loading: () => const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Loading your events...'),
                ],
              ),
            ),
            error: (Object error, StackTrace stackTrace) => _DashboardMessage(
              icon: Icons.cloud_off,
              title: 'Could not load events',
              message: error is AppException
                  ? error.message
                  : 'Failed to load events. Please try again.',
              onRetry: () => ref.invalidate(eventsProvider),
            ),
            data: (List<Event> events) {
              final List<Event> organizerEvents = events
                  .where((Event event) => event.organizerId == user.id)
                  .toList();
              final List<Registration> registrations =
                  registrationsAsync.value ?? const <Registration>[];

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Your Events'),
                  const SizedBox(height: 8),
                  if (organizerEvents.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_note,
                            size: 48,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No events yet. Create your first event.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...organizerEvents.map(
                      (Event event) => Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          title: Text(event.title),
                          subtitle: Text(event.category.name),
                          trailing: Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          onTap: () => context.push('/events/${event.id}'),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text('Sample Registrations: ${registrations.length}'),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () => context.push('/organizer/events/new'),
                    icon: const Icon(Icons.add),
                    label: const Text('Create New Event'),
                  ),
                  const SizedBox(height: 8),
                  if (organizerEvents.isNotEmpty) ...[
                    OutlinedButton.icon(
                      onPressed: () => context.push(
                        '/organizer/events/${organizerEvents.first.id}/edit',
                      ),
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit First Event'),
                    ),
                    const SizedBox(height: 8),
                  ],
                  OutlinedButton.icon(
                    onPressed: () => context.push('/organizer/scanner'),
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scan Attendee Tickets'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _DashboardMessage extends StatelessWidget {
  const _DashboardMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
