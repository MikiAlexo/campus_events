import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/auth/presentation/auth_providers.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/event_repository.dart';

/// Immutable form state for creating or editing an event.
class EventFormState {
  const EventFormState({
    this.title = '',
    this.description = '',
    this.agenda = '',
    this.speakerName = '',
    this.speakerBio = '',
    this.participantLimit = '',
    this.category = EventCategory.tech,
    this.original,
    this.notFound = false,
    this.isSaving = false,
    this.saveError,
  });

  factory EventFormState.fromEvent(Event event) {
    return EventFormState(
      title: event.title,
      description: event.description,
      agenda: event.agenda,
      speakerName: event.speakerName,
      speakerBio: event.speakerBio,
      participantLimit: event.participantLimit.toString(),
      category: event.category,
      original: event,
    );
  }

  final String title;
  final String description;
  final String agenda;
  final String speakerName;
  final String speakerBio;
  final String participantLimit;
  final EventCategory category;
  final Event? original;
  final bool notFound;
  final bool isSaving;
  final String? saveError;

  bool get isEditing => original != null;

  static const Object _unset = Object();

  EventFormState copyWith({
    String? title,
    String? description,
    String? agenda,
    String? speakerName,
    String? speakerBio,
    String? participantLimit,
    EventCategory? category,
    Event? original,
    bool? notFound,
    bool? isSaving,
    Object? saveError = _unset,
  }) {
    return EventFormState(
      title: title ?? this.title,
      description: description ?? this.description,
      agenda: agenda ?? this.agenda,
      speakerName: speakerName ?? this.speakerName,
      speakerBio: speakerBio ?? this.speakerBio,
      participantLimit: participantLimit ?? this.participantLimit,
      category: category ?? this.category,
      original: original ?? this.original,
      notFound: notFound ?? this.notFound,
      isSaving: isSaving ?? this.isSaving,
      saveError: identical(saveError, _unset)
          ? this.saveError
          : saveError as String?,
    );
  }
}

/// Loads the event (when editing) and handles saving to the repository.
final eventEditorProvider = AsyncNotifierProvider.autoDispose
    .family<EventEditorController, EventFormState, String?>(
      EventEditorController.new,
    );

class EventEditorController extends AsyncNotifier<EventFormState> {
  EventEditorController(this.eventId);

  final String? eventId;

  @override
  Future<EventFormState> build() async {
    final String? id = eventId;
    if (id == null) {
      return const EventFormState();
    }
    final EventRepository repository = ref.watch(eventRepositoryProvider);
    final Event? event = await repository.fetchEventById(id);
    if (event == null) {
      return const EventFormState(notFound: true);
    }
    return EventFormState.fromEvent(event);
  }

  void setTitle(String value) => _update((s) => s.copyWith(title: value));
  void setDescription(String value) =>
      _update((s) => s.copyWith(description: value));
  void setAgenda(String value) => _update((s) => s.copyWith(agenda: value));
  void setSpeakerName(String value) =>
      _update((s) => s.copyWith(speakerName: value));
  void setSpeakerBio(String value) =>
      _update((s) => s.copyWith(speakerBio: value));
  void setParticipantLimit(String value) =>
      _update((s) => s.copyWith(participantLimit: value));
  void setCategory(EventCategory value) =>
      _update((s) => s.copyWith(category: value));

  void _update(EventFormState Function(EventFormState) transform) {
    final EventFormState? current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData<EventFormState>(transform(current));
  }

  Future<bool> submit() async {
    final EventFormState? current = state.value;
    if (current == null || current.isSaving || current.notFound) {
      return false;
    }
    final EventFormState saving = current.copyWith(
      isSaving: true,
      saveError: null,
    );
    state = AsyncData<EventFormState>(saving);

    final EventRepository repository = ref.read(eventRepositoryProvider);
    final String organizerId =
        ref.read(currentUserProvider).value?.id ??
        current.original?.organizerId ??
        'user-organizer-1';
    final Event event = Event(
      id: current.original?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: current.title.trim(),
      description: current.description.trim(),
      category: current.category,
      startDateTime: current.original?.startDateTime ?? DateTime.now(),
      endDateTime:
          current.original?.endDateTime ??
          DateTime.now().add(const Duration(hours: 1)),
      agenda: current.agenda.trim(),
      speakerName: current.speakerName.trim(),
      speakerBio: current.speakerBio.trim(),
      imageUrl: current.original?.imageUrl ?? '',
      participantLimit: int.tryParse(current.participantLimit.trim()) ?? 50,
      organizerId: organizerId,
      clubId: current.original?.clubId ?? 'club-1',
      venueId: current.original?.venueId ?? 'venue-1',
    );

    try {
      if (current.isEditing) {
        await repository.updateEvent(event);
      } else {
        await repository.createEvent(event);
      }
      if (!ref.mounted) {
        return false;
      }
      state = AsyncData<EventFormState>(
        current.copyWith(original: event, isSaving: false, saveError: null),
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) {
        return false;
      }
      state = AsyncData<EventFormState>(
        saving.copyWith(isSaving: false, saveError: error.message),
      );
      return false;
    } catch (_) {
      if (!ref.mounted) {
        return false;
      }
      state = AsyncData<EventFormState>(
        saving.copyWith(
          isSaving: false,
          saveError: 'Could not save the event. Please try again.',
        ),
      );
      return false;
    }
  }
}
