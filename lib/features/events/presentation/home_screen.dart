import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/presentation/event_providers.dart';

/// Home screen for discovering and filtering campus events.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Event>> eventsAsync = ref.watch(
      filteredEventsProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Events'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Department Schedule',
            onPressed: () => context.push('/coordinator/schedule'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SearchField(),
            const SizedBox(height: 8),
            const _CategoryChips(),
            const SizedBox(height: 16),
            Expanded(
              child: eventsAsync.when(
                loading: () => const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading events...'),
                    ],
                  ),
                ),
                error: (Object error, StackTrace stackTrace) => _EventsError(
                  message: error is AppException
                      ? error.message
                      : 'Failed to load events. Please try again.',
                  onRetry: () => ref.invalidate(eventsProvider),
                ),
                data: (List<Event> events) {
                  if (events.isEmpty) {
                    return const _EmptyEvents();
                  }
                  return ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Event event = events[index];
                      return _EventCard(
                        title: event.title,
                        subtitle: event.category.name.toUpperCase(),
                        onTap: () => context.push('/events/${event.id}'),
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

class _EventsError extends StatelessWidget {
  const _EventsError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 48),
        Icon(Icons.cloud_off, size: 48, color: colorScheme.error),
        const SizedBox(height: 12),
        const Text(
          'Could not load events',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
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

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 48),
        Icon(Icons.event_busy, size: 48, color: colorScheme.onSurfaceVariant),
        const SizedBox(height: 12),
        Text(
          'No events found. Try another category or search.',
          textAlign: TextAlign.center,
          style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 16),
        ),
      ],
    );
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String query = ref.watch(
      eventFilterProvider.select((EventFilter filter) => filter.query),
    );
    if (_controller.text != query) {
      _controller.text = query;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        key: const ValueKey<String>('event-search'),
        controller: _controller,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search events...',
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            tooltip: 'Clear search',
            icon: const Icon(Icons.clear),
            onPressed: () {
              _controller.clear();
              ref.read(eventFilterProvider.notifier).setQuery('');
            },
          ),
        ),
        onChanged: ref.read(eventFilterProvider.notifier).setQuery,
      ),
    );
  }
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final EventCategory? selected = ref.watch(
      eventFilterProvider.select((EventFilter filter) => filter.category),
    );
    final EventFilterNotifier notifier = ref.read(
      eventFilterProvider.notifier,
    );

    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: [
        _Chip(
          label: 'All',
          selected: selected == null,
          colorScheme: colorScheme,
          onSelected: (_) => notifier.setCategory(null),
        ),
        for (final EventCategory category in EventCategory.values)
          _Chip(
            label: _categoryLabel(category),
            selected: selected == category,
            colorScheme: colorScheme,
            onSelected: (bool value) =>
                notifier.setCategory(value ? category : null),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.colorScheme,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ColorScheme colorScheme;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      backgroundColor: colorScheme.surface,
      selectedColor: colorScheme.primaryContainer,
      labelStyle: TextStyle(color: colorScheme.onSurface, fontSize: 12),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          Icons.event,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

String _categoryLabel(EventCategory category) {
  switch (category) {
    case EventCategory.tech:
      return 'Tech';
    case EventCategory.social:
      return 'Social';
    case EventCategory.career:
      return 'Career';
    case EventCategory.arts:
      return 'Arts';
    case EventCategory.sports:
      return 'Sports';
  }
}
