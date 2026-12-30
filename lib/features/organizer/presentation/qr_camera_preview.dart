import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Live camera preview that reports the first non-empty QR code it detects.
class QrCameraPreview extends StatelessWidget {
  const QrCameraPreview({required this.onCode, super.key});

  /// Called with the raw QR value after it is trimmed.
  final ValueChanged<String> onCode;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return MobileScanner(
      onDetect: (BarcodeCapture capture) {
        for (final Barcode barcode in capture.barcodes) {
          final String? rawValue = barcode.rawValue;
          if (rawValue == null) {
            continue;
          }
          final String value = rawValue.trim();
          if (value.isEmpty) {
            continue;
          }
          onCode(value);
          return;
        }
      },
      placeholderBuilder: (BuildContext context) => ColoredBox(
        color: colorScheme.surfaceContainerHighest,
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorBuilder:
          (BuildContext context, MobileScannerException error) => ColoredBox(
            color: colorScheme.surfaceContainerHighest,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Could not start the camera. Use manual QR entry below.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          ),
    );
  }
}
