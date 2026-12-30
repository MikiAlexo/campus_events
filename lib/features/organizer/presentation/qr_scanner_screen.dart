import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/core/errors/app_exception.dart';
import 'package:campus_events_clubs/features/organizer/domain/qr_scanner_service.dart';
import 'package:campus_events_clubs/features/organizer/presentation/qr_scanner_providers.dart';
import 'package:campus_events_clubs/features/tickets/domain/ticket.dart';
import 'package:campus_events_clubs/features/tickets/presentation/ticket_providers.dart';

/// QR code scanner screen for organizers to verify attendee tickets.
class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(qrScannerPermissionProvider.notifier).refresh();
    }
  }

  Future<void> _verify(String qrCodeValue) async {
    final String value = qrCodeValue.trim();
    if (value.isNotEmpty && _controller.text != value) {
      _controller.text = value;
    }
    await ref.read(qrCheckInProvider.notifier).verify(value);
  }

  Future<void> _openSettings() async {
    final bool opened = await ref
        .read(qrScannerPermissionProvider.notifier)
        .openSettings();
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open app settings. Open settings manually and allow '
            'Camera for this app.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<QrCheckInResult?> checkInAsync = ref.watch(
      qrCheckInProvider,
    );
    final AsyncValue<List<Ticket>> ticketsAsync = ref.watch(
      userTicketsProvider(defaultTicketUserId),
    );
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('QR Ticket Scanner')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _CameraPermissionSection(
            onScannedCode: _verify,
            onOpenSettings: _openSettings,
          ),
          const SizedBox(height: 16),
          Text(
            'Enter Ticket QR Code:',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey<String>('qr-code-input'),
            controller: _controller,
            textInputAction: TextInputAction.done,
            onSubmitted: _verify,
            decoration: const InputDecoration(
              labelText: 'Ticket QR code',
              hintText: 'e.g., CAMPUS-EVT-event-1-user-student-1-001',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.qr_code_2),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _verify(_controller.text),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Verify Ticket'),
          ),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: _CheckInResultView(result: checkInAsync),
          ),
          const SizedBox(height: 16),
          Text(
            'Or select from sample tickets:',
            style: Theme.of(context).textTheme.titleMedium,
          ),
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
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No tickets available for check-in.',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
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

class _CameraPermissionSection extends ConsumerWidget {
  const _CameraPermissionSection({
    required this.onScannedCode,
    required this.onOpenSettings,
  });

  final ValueChanged<String> onScannedCode;
  final Future<void> Function() onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CameraPermissionState> permissionAsync = ref.watch(
      qrScannerPermissionProvider,
    );

    return permissionAsync.when(
      loading: () => const Padding(
        key: ValueKey<String>('qr-permission-loading'),
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Checking camera permission...')),
          ],
        ),
      ),
      error: (Object error, StackTrace stackTrace) => _PermissionPanel(
        key: const ValueKey<String>('qr-permission-error'),
        icon: Icons.videocam_off_outlined,
        title: 'Camera permission not available',
        message: 'Could not check camera permission. Use manual QR entry.',
        actionLabel: 'Try Again',
        onAction: () => ref.invalidate(qrScannerPermissionProvider),
      ),
      data: (CameraPermissionState permission) {
        switch (permission) {
          case CameraPermissionState.granted:
            final QrCameraPreviewBuilder previewBuilder = ref.watch(
              qrCameraPreviewBuilderProvider,
            );
            return Column(
              key: const ValueKey<String>('qr-permission-granted'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Semantics(
                          label: 'Camera preview for QR ticket scanning',
                          container: true,
                          child: previewBuilder(context, onScannedCode),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Point the camera at a ticket QR code.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          case CameraPermissionState.denied:
            return _PermissionPanel(
              key: const ValueKey<String>('qr-permission-denied'),
              icon: Icons.no_photography_outlined,
              title: 'Camera permission needed',
              message:
                  'Allow camera access to scan ticket QR codes with the '
                  'camera, or use manual QR entry below.',
              actionLabel: 'Allow Camera',
              onAction: () => ref
                  .read(qrScannerPermissionProvider.notifier)
                  .requestPermission(),
            );
          case CameraPermissionState.permanentlyDenied:
            return _PermissionPanel(
              key: const ValueKey<String>('qr-permission-permanently-denied'),
              icon: Icons.lock_outline,
              title: 'Camera permission blocked',
              message:
                  'Camera access is blocked. Open app settings, allow Camera, '
                  'then return here. You can also use manual QR entry below.',
              actionLabel: 'Open Settings',
              onAction: onOpenSettings,
            );
          case CameraPermissionState.restricted:
            return const _PermissionPanel(
              key: ValueKey<String>('qr-permission-restricted'),
              icon: Icons.lock_outline,
              title: 'Camera access restricted',
              message:
                  'Camera access is restricted on this device. Use manual QR '
                  'entry below to verify a ticket.',
            );
        }
      },
    );
  }
}

class _PermissionPanel extends StatelessWidget {
  const _PermissionPanel({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: colorScheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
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
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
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
          Expanded(child: Text('Checking ticket...')),
        ],
      );
    }
    if (result.hasError) {
      final Object? error = result.error;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: colorScheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              error is AppException
                  ? error.message
                  : 'Could not verify the ticket. Please try again.',
              key: const ValueKey<String>('qr-result-error'),
              style: TextStyle(color: colorScheme.error),
            ),
          ),
        ],
      );
    }
    final QrCheckInResult? data = result.value;
    if (data == null) {
      return const SizedBox.shrink();
    }
    final Ticket? ticket = data.ticket;
    if (ticket == null) {
      if (data.emptyInput) {
        return Text(
          'Enter a ticket QR code to verify.',
          key: const ValueKey<String>('qr-result-empty'),
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: colorScheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Invalid ticket QR code',
              key: const ValueKey<String>('qr-result-invalid'),
              style: TextStyle(color: colorScheme.error),
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.check_circle, color: colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Ticket checked in! Status: ${ticket.status.name}',
            key: const ValueKey<String>('qr-result-success'),
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SampleTicketsError extends StatelessWidget {
  const _SampleTicketsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Could not load sample tickets',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(message, style: TextStyle(color: colorScheme.onSurfaceVariant)),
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
