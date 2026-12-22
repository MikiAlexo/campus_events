import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:campus_events_clubs/features/events/domain/club.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';

/// Converts an [Event] to a Firestore document map.
Map<String, dynamic> eventToFirestore(Event event) {
  return <String, dynamic>{
    'id': event.id,
    'title': event.title,
    'description': event.description,
    'category': event.category.name,
    'startDateTime': Timestamp.fromDate(event.startDateTime),
    'endDateTime': Timestamp.fromDate(event.endDateTime),
    'agenda': event.agenda,
    'speakerName': event.speakerName,
    'speakerBio': event.speakerBio,
    'imageUrl': event.imageUrl,
    'participantLimit': event.participantLimit,
    'organizerId': event.organizerId,
    'clubId': event.clubId,
    'venueId': event.venueId,
  };
}

/// Converts a Firestore document map to an [Event].
///
/// Throws a [FormatException] when a required field is missing or invalid.
Event eventFromFirestore(Map<String, dynamic> data) {
  final Object? rawCategory = data['category'];
  final EventCategory? category = EventCategory.values
      .where((EventCategory value) => value.name == rawCategory)
      .firstOrNull;
  if (category == null) {
    throw FormatException('Invalid or missing event category: $rawCategory');
  }

  return Event(
    id: _requiredString(data, 'id'),
    title: _requiredString(data, 'title'),
    description: _requiredString(data, 'description'),
    category: category,
    startDateTime: _requiredDate(data['startDateTime'], 'startDateTime'),
    endDateTime: _requiredDate(data['endDateTime'], 'endDateTime'),
    agenda: _requiredString(data, 'agenda'),
    speakerName: _requiredString(data, 'speakerName'),
    speakerBio: _requiredString(data, 'speakerBio'),
    imageUrl: _requiredString(data, 'imageUrl'),
    participantLimit: _requiredInt(data, 'participantLimit'),
    organizerId: _requiredString(data, 'organizerId'),
    clubId: _requiredString(data, 'clubId'),
    venueId: _requiredString(data, 'venueId'),
  );
}

/// Converts a [Club] to a Firestore document map.
Map<String, dynamic> clubToFirestore(Club club) {
  return <String, dynamic>{
    'id': club.id,
    'name': club.name,
    'description': club.description,
    'organizerId': club.organizerId,
  };
}

/// Converts a Firestore document map to a [Club].
///
/// Throws a [FormatException] when a required field is missing or invalid.
Club clubFromFirestore(Map<String, dynamic> data) {
  return Club(
    id: _requiredString(data, 'id'),
    name: _requiredString(data, 'name'),
    description: _requiredString(data, 'description'),
    organizerId: _requiredString(data, 'organizerId'),
  );
}

String _requiredString(Map<String, dynamic> data, String key) {
  final Object? value = data[key];
  if (value is! String) {
    throw FormatException('Missing or invalid field: $key');
  }
  return value;
}

int _requiredInt(Map<String, dynamic> data, String key) {
  final Object? value = data[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  throw FormatException('Missing or invalid field: $key');
}

DateTime _requiredDate(Object? value, String key) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.parse(value);
  }
  throw FormatException('Missing or invalid field: $key');
}
