import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/presentation/event_providers.dart';

/// Displays full details for a single campus event.
class EventDetailsScreen extends ConsumerWidget {
  const EventDetailsScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EventDetails?> detailsAsync = ref.watch(
      eventDetailsProvider(eventId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Event Details')),
      body: detailsAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Loading event details...'),
            ],
          ),
        ),
        error: (Object error, StackTrace stackTrace) => _DetailsError(
          message: error is AppException
              ? error.message
              : 'Failed to load event details. Please try again.',
          onRetry: () => ref.invalidate(eventDetailsProvider(eventId)),
        ),
        data: (EventDetails? details) {
          if (details == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_busy,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  const Text('Event not found'),
                ],
              ),
            );
          }

          final Event event = details.event;
          final venue = details.venue;
          final club = details.club;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Date',
                    value: event.startDateTime.toString().split(' ')[0],
                  ),
                  _InfoRow(
                    icon: Icons.location_on,
                    label: 'Venue',
                    value: venue != null
                        ? '${venue.name} (${venue.building}, Room ${venue.room})'
                        : 'Venue not available',
                  ),
                  _InfoRow(
                    icon: Icons.group,
                    label: 'Club',
                    value: club != null ? club.name : 'Unknown club',
                  ),
                  const Divider(height: 32),
                  _InfoRow(
                    icon: Icons.description,
                    label: 'Agenda',
                    value: event.agenda,
                  ),
                  const Divider(height: 32),
                  _InfoRow(
                    icon: Icons.person,
                    label: 'Speaker',
                    value: event.speakerName,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.speakerBio.isNotEmpty
                        ? 'About: ${event.speakerBio}'
                        : 'Speaker biography not available',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () =>
                              context.push('/events/${event.id}/rsvp-confirm'),
                          child: const Text('RSVP for Event'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push(
                            '/events/${event.id}/ai-summary',
                          ),
                          child: const Text('View AI Event Summary'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/map'),
                    icon: const Icon(Icons.map),
                    label: const Text('View Venue on Campus Map'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailsError extends StatelessWidget {
  const _DetailsError({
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
              'Could not load event details',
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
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
