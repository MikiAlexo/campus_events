import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

/// Displays the user's registered events and digital QR tickets.
class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Registration>> registrationsAsync = ref.watch(
      registrationsProvider(defaultTicketUserId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('My Tickets')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Registered Events'),
            const SizedBox(height: 16),
            Expanded(
              child: registrationsAsync.when(
                loading: () => const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading your registrations...'),
                    ],
                  ),
                ),
                error: (Object error, StackTrace stackTrace) => _TicketsMessage(
                  icon: Icons.cloud_off,
                  iconColor: Theme.of(context).colorScheme.error,
                  title: 'Could not load your registrations',
                  message: error is AppException
                      ? error.message
                      : 'Failed to load your registrations. Please try again.',
                  onRetry: () => ref.invalidate(
                    registrationsProvider(defaultTicketUserId),
                  ),
                ),
                data: (List<Registration> registrations) {
                  if (registrations.isEmpty) {
                    return _TicketsMessage(
                      icon: Icons.confirmation_number_outlined,
                      iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
                      title: 'No tickets yet',
                      message: 'RSVP to an event to see your tickets here.',
                    );
                  }
                  return ListView.builder(
                    itemCount: registrations.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Registration reg = registrations[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text('Event: ${reg.eventId}'),
                          subtitle: Text('Status: ${reg.status.name}'),
                          trailing: const Icon(
                            Icons.qr_code,
                            semanticLabel: 'Ticket QR code',
                          ),
                          onTap: () => context.push('/events/${reg.eventId}'),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.push('/tickets/offline'),
              icon: const Icon(Icons.offline_pin),
              label: const Text('View Offline Tickets'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketsMessage extends StatelessWidget {
  const _TicketsMessage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final Color iconColor;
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
            Icon(icon, size: 48, color: iconColor),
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
