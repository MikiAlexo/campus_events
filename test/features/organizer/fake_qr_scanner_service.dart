import 'package:campus_events_clubs/features/organizer/domain/qr_scanner_service.dart';

/// Test double for [QrScannerService] with controllable permission outcomes.
class FakeQrScannerService implements QrScannerService {
  FakeQrScannerService({
    this.permission = CameraPermissionState.denied,
    this.requestResult,
    this.openSettingsResult = true,
    this.checkError,
    this.requestError,
    this.openSettingsError,
  });

  /// State returned by [checkPermission].
  CameraPermissionState permission;

  /// State returned by [requestPermission]. Defaults to [permission].
  CameraPermissionState? requestResult;

  /// Result returned by [openDeviceSettings].
  bool openSettingsResult;

  Object? checkError;
  Object? requestError;
  Object? openSettingsError;

  int checkCalls = 0;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  @override
  Future<CameraPermissionState> checkPermission() async {
    checkCalls++;
    if (checkError != null) {
      throw checkError!;
    }
    return permission;
  }

  @override
  Future<CameraPermissionState> requestPermission() async {
    requestCalls++;
    if (requestError != null) {
      throw requestError!;
    }
    final CameraPermissionState result = requestResult ?? permission;
    permission = result;
    return result;
  }

  @override
  Future<bool> openDeviceSettings() async {
    openSettingsCalls++;
    if (openSettingsError != null) {
      throw openSettingsError!;
    }
    return openSettingsResult;
  }
}
