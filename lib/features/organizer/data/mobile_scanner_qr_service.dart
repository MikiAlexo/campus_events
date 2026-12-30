import 'package:permission_handler/permission_handler.dart';

import 'package:campus_events_clubs/features/organizer/domain/qr_scanner_service.dart';

/// Reads the current camera permission status.
typedef PermissionStatusReader = Future<PermissionStatus> Function();

/// Opens the device settings page for this app.
typedef DeviceSettingsOpener = Future<bool> Function();

/// Camera permission service backed by `permission_handler`.
///
/// The camera preview itself is drawn by [MobileScanner] in the QR scanner
/// screen. This service keeps permission checks testable behind the
/// [QrScannerService] interface.
class MobileScannerQrService implements QrScannerService {
  MobileScannerQrService({
    PermissionStatusReader? readPermissionStatus,
    PermissionStatusReader? requestPermissionStatus,
    DeviceSettingsOpener? openSettings,
  }) : _readPermissionStatus =
           readPermissionStatus ?? _defaultReadPermissionStatus,
       _requestPermissionStatus =
           requestPermissionStatus ?? _defaultRequestPermissionStatus,
       _openSettings = openSettings ?? openAppSettings;

  final PermissionStatusReader _readPermissionStatus;
  final PermissionStatusReader _requestPermissionStatus;
  final DeviceSettingsOpener _openSettings;

  static Future<PermissionStatus> _defaultReadPermissionStatus() {
    return Permission.camera.status;
  }

  static Future<PermissionStatus> _defaultRequestPermissionStatus() {
    return Permission.camera.request();
  }

  @override
  Future<CameraPermissionState> checkPermission() async {
    return mapPermissionStatus(await _readPermissionStatus());
  }

  @override
  Future<CameraPermissionState> requestPermission() async {
    return mapPermissionStatus(await _requestPermissionStatus());
  }

  @override
  Future<bool> openDeviceSettings() {
    return _openSettings();
  }

  /// Converts a `permission_handler` status to a [CameraPermissionState].
  static CameraPermissionState mapPermissionStatus(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        return CameraPermissionState.granted;
      case PermissionStatus.denied:
        return CameraPermissionState.denied;
      case PermissionStatus.permanentlyDenied:
        return CameraPermissionState.permanentlyDenied;
      case PermissionStatus.restricted:
        return CameraPermissionState.restricted;
    }
  }
}
