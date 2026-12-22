import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

/// QR code scanner screen for organizers to verify attendee tickets.
class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: 'CAMPUS-EVT-event-1-user-student-1-001',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _verify(String qrCodeValue) async {
    await ref.read(qrCheckInProvider.notifier).verify(qrCodeValue);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QrCheckInResult?> checkInAsync = ref.watch(
      qrCheckInProvider,
    );
    final AsyncValue<List<Ticket>> ticketsAsync = ref.watch(
      userTicketsProvider(defaultTicketUserId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('QR Ticket Scanner')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Enter Ticket QR Code:'),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey<String>('qr-code-input'),
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'e.g., CAMPUS-EVT-event-1-user-student-1-001',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _verify(_controller.text),
            child: const Text('Verify Ticket'),
          ),
          const SizedBox(height: 16),
          _CheckInResultView(result: checkInAsync),
          const SizedBox(height: 16),
          const Text('Or select from sample tickets:'),
          const SizedBox(height: 8),
          ticketsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (Object error, StackTrace stackTrace) =>
                _SampleTicketsError(
                  message: error is AppException
                      ? error.message
                      : 'Failed to load sample tickets.',
                  onRetry: () => ref.invalidate(
                    userTicketsProvider(defaultTicketUserId),
                  ),
                ),
            data: (List<Ticket> tickets) {
              if (tickets.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No tickets available for check-in.',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return Column(
                children: [
                  for (final Ticket ticket in tickets)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: ElevatedButton(
                        onPressed: () {
                          _controller.text = ticket.qrCodeValue;
                          _verify(ticket.qrCodeValue);
                        },
                        child: Text('QR: ${ticket.qrCodeValue}'),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CheckInResultView extends StatelessWidget {
  const _CheckInResultView({required this.result});

  final AsyncValue<QrCheckInResult?> result;

  @override
  Widget build(BuildContext context) {
    if (result.isLoading) {
      return const Row(
        key: ValueKey<String>('qr-result-loading'),
        children: [
          SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Checking ticket...'),
        ],
      );
    }
    if (result.hasError) {
      final Object? error = result.error;
      return Text(
        error is AppException
            ? error.message
            : 'Could not verify the ticket. Please try again.',
        key: const ValueKey<String>('qr-result-error'),
        style: const TextStyle(color: Colors.red),
      );
    }
    final QrCheckInResult? data = result.value;
    if (data == null) {
      return const SizedBox.shrink();
    }
    final Ticket? ticket = data.ticket;
    if (ticket == null) {
      return const Text(
        'Invalid ticket QR code',
        key: ValueKey<String>('qr-result-invalid'),
        style: TextStyle(color: Colors.red),
      );
    }
    return Text(
      'Ticket checked in! Status: ${ticket.status.name}',
      key: const ValueKey<String>('qr-result-success'),
      style: const TextStyle(color: Colors.green),
    );
  }
}

class _SampleTicketsError extends StatelessWidget {
  const _SampleTicketsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Could not load sample tickets',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(message),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    );
  }
}
