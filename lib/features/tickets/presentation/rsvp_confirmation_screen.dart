import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

/// Confirms a student's RSVP and links to their digital ticket.
class RsvpConfirmationScreen extends ConsumerWidget {
  const RsvpConfirmationScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Ticket?> rsvpAsync = ref.watch(
      rsvpControllerProvider(eventId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('RSVP Confirmation')),
      body: rsvpAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Saving your RSVP...'),
            ],
          ),
        ),
        error: (Object error, StackTrace stackTrace) => _RsvpMessage(
          icon: Icons.cloud_off,
          iconColor: Theme.of(context).colorScheme.error,
          title: 'Could not save your RSVP',
          message: error is AppException
              ? error.message
              : 'Failed to save your RSVP. Please try again.',
          actionLabel: 'Retry',
          onAction: () =>
              ref.read(rsvpControllerProvider(eventId).notifier).submit(),
        ),
        data: (Ticket? ticket) {
          if (ticket == null) {
            return _RsvpMessage(
              icon: Icons.check_circle,
              iconColor: Theme.of(context).colorScheme.primary,
              title: 'RSVP for $eventId',
              message: 'Confirm your RSVP to get your digital ticket.',
              actionLabel: 'Complete RSVP',
              onAction: () => ref
                  .read(rsvpControllerProvider(eventId).notifier)
                  .submit(),
              showViewTickets: true,
            );
          }
          return _RsvpMessage(
            icon: Icons.check_circle,
            iconColor: Theme.of(context).colorScheme.primary,
            title: 'RSVP Confirmed',
            message: 'Your ticket is ready.\nTicket QR: ${ticket.qrCodeValue}',
            showViewTickets: true,
          );
        },
      ),
    );
  }
}

class _RsvpMessage extends StatelessWidget {
  const _RsvpMessage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.showViewTickets = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showViewTickets;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: iconColor),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
            if (showViewTickets) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/tickets'),
                child: const Text('View My Tickets'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
