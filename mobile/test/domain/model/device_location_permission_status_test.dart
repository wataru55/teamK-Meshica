import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';

void main() {
  group('正常系', () {
    test('whileInUse と always は現在地取得可能として扱う', () {
      expect(
        DeviceLocationPermissionStatus.whileInUse.canFetchCurrentLocation,
        isTrue,
      );
      expect(
        DeviceLocationPermissionStatus.always.canFetchCurrentLocation,
        isTrue,
      );
    });

    test('未許可または判定不能は現在地取得不可として扱う', () {
      expect(
        DeviceLocationPermissionStatus.denied.canFetchCurrentLocation,
        isFalse,
      );
      expect(
        DeviceLocationPermissionStatus.deniedForever.canFetchCurrentLocation,
        isFalse,
      );
      expect(
        DeviceLocationPermissionStatus
            .unableToDetermine
            .canFetchCurrentLocation,
        isFalse,
      );
    });
  });
}
