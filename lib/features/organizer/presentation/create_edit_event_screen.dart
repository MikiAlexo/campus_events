import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/organizer/presentation/create_edit_event_providers.dart';

/// Form screen for creating a new event or editing an existing one.
class CreateEditEventScreen extends ConsumerWidget {
  const CreateEditEventScreen({this.eventId, super.key});

  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isEditing = eventId != null;
    final AsyncValue<EventFormState> formAsync = ref.watch(
      eventEditorProvider(eventId),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'Create Event'),
      ),
      body: formAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Loading event form...'),
            ],
          ),
        ),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 48, color: Colors.red),
                const SizedBox(height: 12),
                const Text(
                  'Could not load the event',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  error is AppException
                      ? error.message
                      : 'Please try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () =>
                      ref.invalidate(eventEditorProvider(eventId)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (EventFormState form) {
          if (form.notFound) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_busy, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Event not found'),
                ],
              ),
            );
          }

          final EventEditorController controller = ref.read(
            eventEditorProvider(eventId).notifier,
          );

          return Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const ValueKey<String>('event-title'),
                    initialValue: form.title,
                    decoration: const InputDecoration(labelText: 'Title'),
                    onChanged: controller.setTitle,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey<String>('event-description'),
                    initialValue: form.description,
                    decoration: const InputDecoration(labelText: 'Description'),
                    onChanged: controller.setDescription,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<EventCategory>(
                    initialValue: form.category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: EventCategory.values
                        .map(
                          (EventCategory category) =>
                              DropdownMenuItem<EventCategory>(
                                value: category,
                                child: Text(category.name),
                              ),
                        )
                        .toList(),
                    onChanged: (EventCategory? value) {
                      if (value != null) {
                        controller.setCategory(value);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey<String>('event-agenda'),
                    initialValue: form.agenda,
                    decoration: const InputDecoration(labelText: 'Agenda'),
                    onChanged: controller.setAgenda,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey<String>('event-speaker-name'),
                    initialValue: form.speakerName,
                    decoration: const InputDecoration(
                      labelText: 'Speaker Name',
                    ),
                    onChanged: controller.setSpeakerName,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey<String>('event-speaker-bio'),
                    initialValue: form.speakerBio,
                    decoration: const InputDecoration(
                      labelText: 'Speaker Bio',
                    ),
                    onChanged: controller.setSpeakerBio,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey<String>('event-participant-limit'),
                    initialValue: form.participantLimit,
                    decoration: const InputDecoration(
                      labelText: 'Participant Limit',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: controller.setParticipantLimit,
                  ),
                  const SizedBox(height: 16),
                  if (form.saveError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        border: Border.all(color: Colors.red.shade200),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        form.saveError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  ElevatedButton(
                    onPressed: form.isSaving
                        ? null
                        : () async {
                            final bool saved = await controller.submit();
                            if (saved && context.mounted) {
                              context.go('/organizer');
                            }
                          },
                    child: form.isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isEditing ? 'Update Event' : 'Create Event'),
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
