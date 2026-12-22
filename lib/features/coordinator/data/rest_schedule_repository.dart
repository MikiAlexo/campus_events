import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/coordinator/data/schedule_booking_dto.dart';
import 'package:campus_events_clubs/features/coordinator/domain/schedule_repository.dart';
import 'package:campus_events_clubs/features/events/domain/event.dart';
import 'package:campus_events_clubs/features/events/domain/event_repository.dart';

/// REST-backed [ScheduleRepository] that fetches bookings and conflicts from
/// the Node.js/Express schedule service.
class RestScheduleRepository implements ScheduleRepository {
  RestScheduleRepository({
    required this._client,
    required this._eventRepository,
    this.baseUrl = defaultBaseUrl,
    this.timeout = const Duration(seconds: 10),
  });

  /// Default base URL. Override with `--dart-define=SCHEDULE_API_BASE_URL=...`
  /// (e.g. `http://10.0.2.2:3000` on an Android emulator).
  static const String defaultBaseUrl = String.fromEnvironment(
    'SCHEDULE_API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  final http.Client _client;
  final EventRepository _eventRepository;
  final String baseUrl;
  final Duration timeout;

  @override
  Future<List<Event>> getEventsForVenue(String venueId) async {
    final uri = Uri.parse('$baseUrl/api/bookings').replace(
      queryParameters: {'venueId': venueId},
    );

    final decoded = await _getJsonList(uri);

    try {
      final events = <Event>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Each booking must be a JSON object.');
        }
        events.add(ScheduleBookingDto.fromJson(item).toEvent());
      }
      events.sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
      return events;
    } on FormatException catch (error) {
      throw NetworkException(
        'Invalid booking data received from schedule service.',
        cause: error,
      );
    }
  }

  @override
  Future<List<VenueConflict>> findVenueConflicts() async {
    final uri = Uri.parse('$baseUrl/api/bookings/conflicts');
    final decoded = await _getJsonList(uri);

    try {
      final conflicts = <VenueConflict>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Each conflict must be a JSON object.');
        }
        final dto = ScheduleConflictDto.fromJson(item);
        final venue = _eventRepository.getVenueById(dto.venueId);
        if (venue != null) {
          conflicts.add(dto.toVenueConflict(venue: venue));
        }
      }
      return conflicts;
    } on FormatException catch (error) {
      throw NetworkException(
        'Invalid conflict data received from schedule service.',
        cause: error,
      );
    }
  }

  Future<List<dynamic>> _getJsonList(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException catch (error) {
      throw NetworkException(
        'Schedule service timed out. Please try again.',
        cause: error,
      );
    } on SocketException catch (error) {
      throw NetworkException(
        'Could not reach the schedule service. Make sure the REST server is running.',
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw NetworkException(
        'Network error while contacting the schedule service.',
        cause: error,
      );
    }

    if (response.statusCode != 200) {
      throw NetworkException(
        'Schedule service returned an error (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    try {
      final Object? decoded = jsonDecode(response.body);
      if (decoded is! List<dynamic>) {
        throw const FormatException('Expected a JSON array response.');
      }
      return decoded;
    } on FormatException catch (error) {
      throw NetworkException(
        'Could not parse response from schedule service.',
        cause: error,
      );
    }
  }
}
