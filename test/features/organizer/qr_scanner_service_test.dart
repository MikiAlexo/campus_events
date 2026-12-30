import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:campus_events_clubs/features/organizer/data/mobile_scanner_qr_service.dart';
import 'package:campus_events_clubs/features/organizer/domain/qr_scanner_service.dart';

void main() {
  group('MobileScannerQrService', () {
    test('maps every permission status to a camera permission state', () {
      expect(
        MobileScannerQrService.mapPermissionStatus(PermissionStatus.granted),
        equals(CameraPermissionState.granted),
      );
      expect(
        MobileScannerQrService.mapPermissionStatus(PermissionStatus.limited),
        equals(CameraPermissionState.granted),
      );
      expect(
        MobileScannerQrService.mapPermissionStatus(PermissionStatus.denied),
        equals(CameraPermissionState.denied),
      );
      expect(
        MobileScannerQrService.mapPermissionStatus(
          PermissionStatus.permanentlyDenied,
        ),
        equals(CameraPermissionState.permanentlyDenied),
      );
      expect(
        MobileScannerQrService.mapPermissionStatus(PermissionStatus.restricted),
        equals(CameraPermissionState.restricted),
      );
    });

    test('checkPermission returns the mapped read status', () async {
      final MobileScannerQrService service = MobileScannerQrService(
        readPermissionStatus: () async => PermissionStatus.permanentlyDenied,
      );

      expect(
        await service.checkPermission(),
        equals(CameraPermissionState.permanentlyDenied),
      );
    });

    test('requestPermission returns the mapped request status', () async {
      int requests = 0;
      final MobileScannerQrService service = MobileScannerQrService(
        requestPermissionStatus: () async {
          requests++;
          return PermissionStatus.granted;
        },
      );

      expect(
        await service.requestPermission(),
        equals(CameraPermissionState.granted),
      );
      expect(requests, equals(1));
    });

    test('openDeviceSettings delegates to the settings opener', () async {
      int opens = 0;
      final MobileScannerQrService service = MobileScannerQrService(
        openSettings: () async {
          opens++;
          return true;
        },
      );

      expect(await service.openDeviceSettings(), isTrue);
      expect(opens, equals(1));
    });

    test('openDeviceSettings returns false when settings do not open', () async {
      final MobileScannerQrService service = MobileScannerQrService(
        openSettings: () async => false,
      );

      expect(await service.openDeviceSettings(), isFalse);
    });
  });
}
