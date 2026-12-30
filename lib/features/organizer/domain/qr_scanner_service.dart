/// All possible camera permission states handled by the QR scanner.
enum CameraPermissionState {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

/// Contract for camera permission checks and QR ticket scanning.
abstract interface class QrScannerService {
  Future<CameraPermissionState> checkPermission();
  Future<CameraPermissionState> requestPermission();
  Future<bool> openDeviceSettings();
}
