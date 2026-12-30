import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

/// Displays cached digital tickets for offline venue check-in.
class OfflineTicketsScreen extends ConsumerWidget {
  const OfflineTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Ticket>> ticketsAsync = ref.watch(
      userTicketsProvider(defaultTicketUserId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Offline Tickets')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tickets Available Offline'),
            const SizedBox(height: 16),
            Expanded(
              child: ticketsAsync.when(
                loading: () => const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading offline tickets...'),
                    ],
                  ),
                ),
                error: (Object error, StackTrace stackTrace) => _OfflineMessage(
                  icon: Icons.cloud_off,
                  iconColor: Theme.of(context).colorScheme.error,
                  title: 'Could not load offline tickets',
                  message: error is AppException
                      ? error.message
                      : 'Failed to load offline tickets. Please try again.',
                  onRetry: () => ref.invalidate(
                    userTicketsProvider(defaultTicketUserId),
                  ),
                ),
                data: (List<Ticket> tickets) {
                  if (tickets.isEmpty) {
                    return _OfflineMessage(
                      icon: Icons.offline_pin_outlined,
                      iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
                      title: 'No offline tickets yet',
                      message:
                          'Your tickets are saved on this device after you RSVP.',
                    );
                  }
                  return ListView.builder(
                    itemCount: tickets.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Ticket ticket = tickets[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: Icon(
                            Icons.qr_code,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text('Ticket ${ticket.id}'),
                          subtitle: Text(
                            'QR: ${ticket.qrCodeValue}\nStatus: ${ticket.status.name}',
                          ),
                          isThreeLine: true,
                          trailing: Icon(
                            ticket.status == TicketStatus.checkedIn
                                ? Icons.check_circle
                                : Icons.qr_code,
                            semanticLabel:
                                ticket.status == TicketStatus.checkedIn
                                ? 'Checked in'
                                : 'Valid ticket',
                            color: ticket.status == TicketStatus.checkedIn
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineMessage extends StatelessWidget {
  const _OfflineMessage({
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
