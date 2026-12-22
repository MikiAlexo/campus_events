import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/coordinator/domain/schedule_repository.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';

// ── Providers ─────────────────────────────────────────────────────────────

/// Provides venue conflicts fetched asynchronously from the REST schedule API.
final venueConflictsProvider = FutureProvider<List<VenueConflict>>((ref) {
  return ref.watch(scheduleRepositoryProvider).findVenueConflicts();
});

/// Provides room bookings for a single venue from the REST schedule API.
final venueBookingsProvider =
    FutureProvider.family<List<Event>, String>((ref, venueId) {
  return ref.watch(scheduleRepositoryProvider).getEventsForVenue(venueId);
});

/// Provides the list of all campus venues.
final allVenuesProvider = Provider<List<Venue>>((ref) {
  return ref.watch(eventRepositoryProvider).getVenues();
});

// ── Main Screen ───────────────────────────────────────────────────────────

/// Shows venue bookings and highlights scheduling conflicts from the REST API,
/// with loading, error (with retry), and empty states.
class DepartmentScheduleScreen extends ConsumerWidget {
  const DepartmentScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venues = ref.watch(allVenuesProvider);
    final conflictsAsync = ref.watch(venueConflictsProvider);

    Future<void> refreshAll() async {
      ref.invalidate(venueConflictsProvider);
      for (final venue in venues) {
        ref.invalidate(venueBookingsProvider(venue.id));
      }
      await ref.read(venueConflictsProvider.future);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Department Schedule'),
        actions: [
          IconButton(
            tooltip: 'Refresh schedule',
            onPressed: () {
              ref.invalidate(venueConflictsProvider);
              for (final venue in venues) {
                ref.invalidate(venueBookingsProvider(venue.id));
              }
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: refreshAll,
        child: conflictsAsync.when(
          loading: () => const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Loading department schedule...'),
              ],
            ),
          ),
          error: (error, _) => _ErrorState(
            message: error is AppException
                ? error.message
                : 'Failed to load schedule. Please try again.',
            onRetry: () {
              ref.invalidate(venueConflictsProvider);
              for (final venue in venues) {
                ref.invalidate(venueBookingsProvider(venue.id));
              }
            },
          ),
          data: (conflicts) {
            if (venues.isEmpty && conflicts.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  SizedBox(height: 80),
                  Icon(Icons.event_busy, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'No venues or bookings available right now.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (conflicts.isNotEmpty) ...[
                  _ConflictBanner(count: conflicts.length),
                  const SizedBox(height: 12),
                  const Text(
                    'Scheduling Conflicts',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final conflict in conflicts)
                    _ConflictCard(conflict: conflict),
                  const SizedBox(height: 20),
                ] else ...[
                  const _NoConflictsBanner(),
                  const SizedBox(height: 20),
                ],
                const Text(
                  'All Venue Bookings',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (venues.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No venues found.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  for (final venue in venues) _VenueSection(venue: venue),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Error State ───────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 80),
        const Icon(Icons.cloud_off, size: 48, color: Colors.red),
        const SizedBox(height: 12),
        const Text(
          'Could not load schedule',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
      ],
    );
  }
}

// ── Conflict Banners ──────────────────────────────────────────────────────

class _ConflictBanner extends StatelessWidget {
  const _ConflictBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        border: Border.all(color: Colors.red),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count venue conflict(s) detected! Review overlapping bookings below.',
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoConflictsBanner extends StatelessWidget {
  const _NoConflictsBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        border: Border.all(color: Colors.green),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.green),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'No venue scheduling conflicts detected.',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Conflict Card ─────────────────────────────────────────────────────────

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({required this.conflict});

  final VenueConflict conflict;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red[50],
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${conflict.venue.name}  —  ${conflict.venue.building}, Room ${conflict.venue.room}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Text('Event A: ${conflict.firstEvent.title}'),
            Text(
              '  ${_formatDate(conflict.firstEvent.startDateTime)} – ${_formatDate(conflict.firstEvent.endDateTime)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Text('Event B: ${conflict.secondEvent.title}'),
            Text(
              '  ${_formatDate(conflict.secondEvent.startDateTime)} – ${_formatDate(conflict.secondEvent.endDateTime)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Venue Section ─────────────────────────────────────────────────────────

class _VenueSection extends ConsumerWidget {
  const _VenueSection({required this.venue});

  final Venue venue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(venueBookingsProvider(venue.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          margin: const EdgeInsets.only(bottom: 6),
          color: Colors.grey[200],
          child: Text(
            '${venue.name}  |  ${venue.building}  |  Capacity: ${venue.capacity}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        bookingsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (error, _) => Padding(
            padding: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    error is AppException
                        ? error.message
                        : 'Could not load bookings for this venue.',
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    ref.invalidate(venueBookingsProvider(venue.id));
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (events) {
            if (events.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(left: 12, bottom: 8),
                child: Text(
                  'No events scheduled.',
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }
            return Column(
              children: [
                for (final event in events) _EventTile(event: event),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

// ── Event Tile ─────────────────────────────────────────────────────────────

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: const Icon(Icons.event),
        title: Text(event.title),
        subtitle: Text(
          '${_formatDate(event.startDateTime)} – ${_formatDate(event.endDateTime)}\n'
          'Category: ${event.category.name}',
        ),
        isThreeLine: true,
      ),
    );
  }
}

String _formatDate(DateTime dt) {
  final month = dt.month.toString().padLeft(2, '0');
  final day = dt.day.toString().padLeft(2, '0');
  final hour = dt.hour.toString().padLeft(2, '0');
  final minute = dt.minute.toString().padLeft(2, '0');
  return '${dt.year}-$month-$day $hour:$minute';
}
