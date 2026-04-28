import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_device_location_repository.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';

void main() {
  group('正常系', () {
    test('モック permission 状態を返す', () async {
      final repository = MockDeviceLocationRepository();

      final status = await repository.checkDeviceLocationPermission();

      expect(status, DeviceLocationPermissionStatus.whileInUse);
    });

    test('モック現在地を返す', () async {
      final repository = MockDeviceLocationRepository();

      final location = await repository.fetchCurrentDeviceLocation();

      expect(
        location,
        const DeviceLocation(latitude: 35.681236, longitude: 139.767125),
      );
    });
  });
}
