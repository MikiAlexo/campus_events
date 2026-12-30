import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/data/repository_providers.dart';
import 'package:campus_events_clubs/features/tickets/domain/registration.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';

/// User id used by the local RSVP and ticket screens.
const String defaultTicketUserId = 'user-student-1';

/// Live registrations for one user, backed by the active ticket repository.
final registrationsProvider =
    StreamProvider.autoDispose.family<List<Registration>, String>((
      ref,
      userId,
    ) {
      return ref.watch(ticketRepositoryProvider).watchRegistrationsForUser(
        userId,
      );
    });

/// Live tickets for one user, backed by the active ticket repository.
final userTicketsProvider =
    StreamProvider.autoDispose.family<List<Ticket>, String>((ref, userId) {
      return ref.watch(ticketRepositoryProvider).watchTicketsForUser(userId);
    });

/// Creates an RSVP and ticket for the event, with loading and error state.
final rsvpControllerProvider = AsyncNotifierProvider.autoDispose
    .family<RsvpController, Ticket?, String>(RsvpController.new);

class RsvpController extends AsyncNotifier<Ticket?> {
  RsvpController(this.eventId);

  final String eventId;

  /// `null` means the user has not confirmed the RSVP yet.
  @override
  FutureOr<Ticket?> build() => null;

  Future<bool> submit() async {
    state = const AsyncLoading<Ticket?>();
    final AsyncValue<Ticket?> result = await AsyncValue.guard<Ticket?>(
      () => ref
          .read(ticketRepositoryProvider)
          .rsvpToEvent(userId: defaultTicketUserId, eventId: eventId),
    );
    if (!ref.mounted) {
      return false;
    }
    state = result;
    return !result.hasError;
  }
}

/// Result of one QR check-in attempt.
class QrCheckInResult {
  const QrCheckInResult({required this.ticket, this.emptyInput = false});

  /// The checked-in ticket, or `null` when the QR code is not valid.
  final Ticket? ticket;

  /// True when the organizer submitted an empty QR code.
  final bool emptyInput;
}

/// Checks in a ticket by QR code, with loading and error state.
final qrCheckInProvider =
    AsyncNotifierProvider.autoDispose<QrCheckInController, QrCheckInResult?>(
      QrCheckInController.new,
    );

class QrCheckInController extends AsyncNotifier<QrCheckInResult?> {
  /// `null` means no check-in has been attempted yet.
  @override
  FutureOr<QrCheckInResult?> build() => null;

  Future<void> verify(String qrCodeValue) async {
    final String value = qrCodeValue.trim();
    if (value.isEmpty) {
      state = const AsyncData<QrCheckInResult?>(
        QrCheckInResult(ticket: null, emptyInput: true),
      );
      return;
    }
    state = const AsyncLoading<QrCheckInResult?>();
    final AsyncValue<QrCheckInResult?> result =
        await AsyncValue.guard<QrCheckInResult?>(() async {
          final Ticket? ticket = await ref
              .read(ticketRepositoryProvider)
              .checkInTicket(value);
          return QrCheckInResult(ticket: ticket);
        });
    if (!ref.mounted) {
      return;
    }
    state = result;
  }

  void reset() {
    state = const AsyncData<QrCheckInResult?>(null);
  }
}
