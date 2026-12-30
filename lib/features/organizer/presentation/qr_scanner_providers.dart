import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_events_clubs/features/organizer/data/mobile_scanner_qr_service.dart';
import 'package:campus_events_clubs/features/organizer/domain/qr_scanner_service.dart';
import 'package:campus_events_clubs/features/organizer/presentation/qr_camera_preview.dart';

/// Builds the camera preview and forwards each detected QR code value.
typedef QrCameraPreviewBuilder =
    Widget Function(BuildContext context, ValueChanged<String> onCode);

/// Camera permission and settings service for the QR scanner.
final qrScannerServiceProvider = Provider<QrScannerService>((ref) {
  return MobileScannerQrService();
});

/// Camera preview builder. Tests override this to avoid the camera plugin.
final qrCameraPreviewBuilderProvider = Provider<QrCameraPreviewBuilder>((ref) {
  return (BuildContext context, ValueChanged<String> onCode) {
    return QrCameraPreview(onCode: onCode);
  };
});

/// Camera permission state for the QR scanner screen.
final qrScannerPermissionProvider = AsyncNotifierProvider.autoDispose<
  QrScannerPermissionController,
  CameraPermissionState
>(QrScannerPermissionController.new);

class QrScannerPermissionController extends AsyncNotifier<CameraPermissionState> {
  @override
  Future<CameraPermissionState> build() {
    return ref.watch(qrScannerServiceProvider).checkPermission();
  }

  /// Requests camera permission again and stores the new state.
  Future<void> requestPermission() async {
    final QrScannerService service = ref.read(qrScannerServiceProvider);
    state = const AsyncLoading<CameraPermissionState>();
    final AsyncValue<CameraPermissionState> result =
        await AsyncValue.guard<CameraPermissionState>(service.requestPermission);
    if (!ref.mounted) {
      return;
    }
    state = result;
  }

  /// Re-checks camera permission, for example after returning from settings.
  Future<void> refresh() async {
    final QrScannerService service = ref.read(qrScannerServiceProvider);
    final AsyncValue<CameraPermissionState> result =
        await AsyncValue.guard<CameraPermissionState>(service.checkPermission);
    if (!ref.mounted) {
      return;
    }
    state = result;
  }

  /// Opens the device settings page. Returns false when settings do not open.
  Future<bool> openSettings() async {
    try {
      return await ref.read(qrScannerServiceProvider).openDeviceSettings();
    } catch (_) {
      return false;
    }
  }
}
