import 'package:campus_events_clubs/features/coordinator/domain/schedule_repository.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/venue.dart';

/// Data transfer object representing a room booking returned by the REST API.
class ScheduleBookingDto {
  const ScheduleBookingDto({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.startDateTime,
    required this.endDateTime,
    required this.agenda,
    required this.speakerName,
    required this.speakerBio,
    required this.imageUrl,
    required this.participantLimit,
    required this.organizerId,
    required this.clubId,
    required this.venueId,
  });

  factory ScheduleBookingDto.fromJson(Map<String, dynamic> json) {
    final id = _readRequiredString(json, 'id');
    final title = _readRequiredString(json, 'title');
    final description = _readRequiredString(json, 'description');
    final category = _readRequiredString(json, 'category');
    final startDateTime = _readRequiredString(json, 'startDateTime');
    final endDateTime = _readRequiredString(json, 'endDateTime');
    final agenda = _readRequiredString(json, 'agenda');
    final speakerName = _readRequiredString(json, 'speakerName');
    final speakerBio = _readRequiredString(json, 'speakerBio');
    final imageUrl = _readRequiredString(json, 'imageUrl');
    final participantLimit = json['participantLimit'];
    final organizerId = _readRequiredString(json, 'organizerId');
    final clubId = _readRequiredString(json, 'clubId');
    final venueId = _readRequiredString(json, 'venueId');

    if (participantLimit is! int) {
      throw const FormatException(
        'Field "participantLimit" must be an integer.',
      );
    }

    return ScheduleBookingDto(
      id: id,
      title: title,
      description: description,
      category: category,
      startDateTime: startDateTime,
      endDateTime: endDateTime,
      agenda: agenda,
      speakerName: speakerName,
      speakerBio: speakerBio,
      imageUrl: imageUrl,
      participantLimit: participantLimit,
      organizerId: organizerId,
      clubId: clubId,
      venueId: venueId,
    );
  }

  final String id;
  final String title;
  final String description;
  final String category;
  final String startDateTime;
  final String endDateTime;
  final String agenda;
  final String speakerName;
  final String speakerBio;
  final String imageUrl;
  final int participantLimit;
  final String organizerId;
  final String clubId;
  final String venueId;

  /// Maps this REST DTO into a domain [Event] entity.
  Event toEvent() {
    final parsedCategory = EventCategory.values.firstWhere(
      (value) => value.name == category.toLowerCase(),
      orElse: () => EventCategory.tech,
    );

    return Event(
      id: id,
      title: title,
      description: description,
      category: parsedCategory,
      startDateTime: DateTime.parse(startDateTime).toLocal(),
      endDateTime: DateTime.parse(endDateTime).toLocal(),
      agenda: agenda,
      speakerName: speakerName,
      speakerBio: speakerBio,
      imageUrl: imageUrl,
      participantLimit: participantLimit,
      organizerId: organizerId,
      clubId: clubId,
      venueId: venueId,
    );
  }

  static String _readRequiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Field "$key" must be a non-empty string.');
    }
    return value;
  }
}

/// Data transfer object representing a venue conflict returned by the REST API.
class ScheduleConflictDto {
  const ScheduleConflictDto({
    required this.venueId,
    required this.firstEvent,
    required this.secondEvent,
  });

  factory ScheduleConflictDto.fromJson(Map<String, dynamic> json) {
    final venueId = json['venueId'];
    final firstEventJson = json['firstEvent'];
    final secondEventJson = json['secondEvent'];

    if (venueId is! String || venueId.isEmpty) {
      throw const FormatException(
        'Field "venueId" must be a non-empty string.',
      );
    }
    if (firstEventJson is! Map<String, dynamic>) {
      throw const FormatException(
        'Field "firstEvent" must be a JSON object.',
      );
    }
    if (secondEventJson is! Map<String, dynamic>) {
      throw const FormatException(
        'Field "secondEvent" must be a JSON object.',
      );
    }

    return ScheduleConflictDto(
      venueId: venueId,
      firstEvent: ScheduleBookingDto.fromJson(firstEventJson),
      secondEvent: ScheduleBookingDto.fromJson(secondEventJson),
    );
  }

  final String venueId;
  final ScheduleBookingDto firstEvent;
  final ScheduleBookingDto secondEvent;

  /// Maps this REST conflict DTO into a domain [VenueConflict] entity.
  VenueConflict toVenueConflict({required Venue venue}) {
    return VenueConflict(
      venue: venue,
      firstEvent: firstEvent.toEvent(),
      secondEvent: secondEvent.toEvent(),
    );
  }
}
