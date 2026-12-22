import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/coordinator/data/rest_schedule_repository.dart';
import 'package:campus_events_clubs/features/coordinator/data/schedule_booking_dto.dart';
import 'package:campus_events_clubs/features/events/data/in_memory_event_repository.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';

Map<String, dynamic> _sampleBookingJson({
  String id = 'event-1',
  String title = 'Flutter Workshop',
  String venueId = 'venue-2',
  String start = '2026-12-05T09:00:00Z',
  String end = '2026-12-05T12:00:00Z',
  String category = 'tech',
}) {
  return {
    'id': id,
    'title': title,
    'description': 'Hands-on workshop',
    'category': category,
    'startDateTime': start,
    'endDateTime': end,
    'agenda': '09:00 Intro',
    'speakerName': 'Meron Tadesse',
    'speakerBio': 'Senior developer',
    'imageUrl': 'https://example.com/image.png',
    'participantLimit': 60,
    'organizerId': 'user-organizer-1',
    'clubId': 'club-1',
    'venueId': venueId,
  };
}

void main() {
  group('ScheduleBookingDto', () {
    test('parses valid JSON and maps to domain Event', () {
      final dto = ScheduleBookingDto.fromJson(_sampleBookingJson());
      final event = dto.toEvent();

      expect(event.id, equals('event-1'));
      expect(event.title, equals('Flutter Workshop'));
      expect(event.category, equals(EventCategory.tech));
      expect(event.venueId, equals('venue-2'));
      expect(event.participantLimit, equals(60));
    });

    test('throws FormatException when a required field is missing', () {
      final json = _sampleBookingJson()..remove('title');
      expect(
        () => ScheduleBookingDto.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('RestScheduleRepository.getEventsForVenue', () {
    test('returns sorted events on 200 OK and sends venueId query param',
        () async {
      Uri? capturedUri;
      final client = MockClient((request) async {
        capturedUri = request.url;
        final payload = [
          _sampleBookingJson(
            id: 'event-2',
            title: 'AI Seminar',
            start: '2026-12-05T10:30:00Z',
            end: '2026-12-05T13:00:00Z',
          ),
          _sampleBookingJson(
            id: 'event-1',
            title: 'Flutter Workshop',
            start: '2026-12-05T09:00:00Z',
            end: '2026-12-05T12:00:00Z',
          ),
        ];
        return http.Response(jsonEncode(payload), 200);
      });

      final repo = RestScheduleRepository(
        client: client,
        eventRepository: InMemoryEventRepository(),
        baseUrl: 'http://test.local',
      );

      final events = await repo.getEventsForVenue('venue-2');

      expect(capturedUri?.path, equals('/api/bookings'));
      expect(capturedUri?.queryParameters['venueId'], equals('venue-2'));
      expect(events.length, equals(2));
      expect(events.first.id, equals('event-1'));
      expect(events.last.id, equals('event-2'));
    });

    test('returns empty list when API returns []', () async {
      final client = MockClient((_) async => http.Response('[]', 200));
      final repo = RestScheduleRepository(
        client: client,
        eventRepository: InMemoryEventRepository(),
        baseUrl: 'http://test.local',
      );

      final events = await repo.getEventsForVenue('venue-999');
      expect(events, isEmpty);
    });

    test('throws NetworkException with statusCode on non-200 response',
        () async {
      final client = MockClient(
        (_) async => http.Response('Internal Server Error', 500),
      );
      final repo = RestScheduleRepository(
        client: client,
        eventRepository: InMemoryEventRepository(),
        baseUrl: 'http://test.local',
      );

      await expectLater(
        () => repo.getEventsForVenue('venue-2'),
        throwsA(
          isA<NetworkException>()
              .having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('throws NetworkException on client exception', () async {
      final client = MockClient(
        (_) async => throw http.ClientException('Connection refused'),
      );
      final repo = RestScheduleRepository(
        client: client,
        eventRepository: InMemoryEventRepository(),
        baseUrl: 'http://test.local',
      );

      await expectLater(
        () => repo.getEventsForVenue('venue-2'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws NetworkException on malformed JSON', () async {
      final client = MockClient((_) async => http.Response('{not valid', 200));
      final repo = RestScheduleRepository(
        client: client,
        eventRepository: InMemoryEventRepository(),
        baseUrl: 'http://test.local',
      );

      await expectLater(
        () => repo.getEventsForVenue('venue-2'),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('RestScheduleRepository.findVenueConflicts', () {
    test('parses conflicts and maps to VenueConflict domain objects', () async {
      final client = MockClient((request) async {
        expect(request.url.path, equals('/api/bookings/conflicts'));
        final payload = [
          {
            'venueId': 'venue-2',
            'firstEvent': _sampleBookingJson(
              id: 'event-1',
              title: 'Flutter Workshop',
            ),
            'secondEvent': _sampleBookingJson(
              id: 'event-2',
              title: 'AI Seminar',
              start: '2026-12-05T10:30:00Z',
              end: '2026-12-05T13:00:00Z',
            ),
          },
        ];
        return http.Response(jsonEncode(payload), 200);
      });

      final repo = RestScheduleRepository(
        client: client,
        eventRepository: InMemoryEventRepository(),
        baseUrl: 'http://test.local',
      );

      final conflicts = await repo.findVenueConflicts();

      expect(conflicts.length, equals(1));
      expect(conflicts.first.venue.id, equals('venue-2'));
      expect(conflicts.first.firstEvent.id, equals('event-1'));
      expect(conflicts.first.secondEvent.id, equals('event-2'));
    });

    test('throws NetworkException on non-200 response', () async {
      final client = MockClient(
        (_) async => http.Response('Service Unavailable', 503),
      );
      final repo = RestScheduleRepository(
        client: client,
        eventRepository: InMemoryEventRepository(),
        baseUrl: 'http://test.local',
      );

      await expectLater(
        repo.findVenueConflicts,
        throwsA(
          isA<NetworkException>()
              .having((e) => e.statusCode, 'statusCode', 503),
        ),
      );
    });
  });
}
