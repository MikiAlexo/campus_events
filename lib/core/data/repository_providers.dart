import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:campus_events_clubs/features/auth/data/firebase_auth_repository.dart';
import 'package:campus_events_clubs/features/auth/domain/auth_repository.dart';
import 'package:campus_events_clubs/features/coordinator/data/rest_schedule_repository.dart';
import 'package:campus_events_clubs/features/coordinator/domain/schedule_repository.dart';
import 'package:campus_events_clubs/features/events/data/firestore_event_repository.dart';
import 'package:campus_events_clubs/features/events/domain/event_repository.dart';
import 'package:campus_events_clubs/features/tickets/data/drift_ticket_repository.dart';
import 'package:campus_events_clubs/features/tickets/data/local/app_database.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket_repository.dart';

/// Shared HTTP client disposed automatically when the provider scope closes.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Repository providers wired to active implementations.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(),
);

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => FirestoreEventRepository(),
);

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  final LocalDatabase database = LocalDatabase.open();
  ref.onDispose(() {
    unawaited(database.close());
  });
  return DriftTicketRepository(database);
});

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => RestScheduleRepository(
    client: ref.watch(httpClientProvider),
    eventRepository: ref.watch(eventRepositoryProvider),
  ),
);
