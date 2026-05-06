import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';

/// モック起動用の現在地 Repository です。
final class MockDeviceLocationRepository implements DeviceLocationRepository {
  @override
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission() async {
    await Future<void>.delayed(mockRepositoryLatency);

    return DeviceLocationPermissionStatus.whileInUse;
  }

  @override
  Future<DeviceLocationPermissionStatus>
  requestDeviceLocationPermission() async {
    await Future<void>.delayed(mockRepositoryLatency);

    return DeviceLocationPermissionStatus.whileInUse;
  }

  @override
  Future<DeviceLocation> fetchCurrentDeviceLocation() async {
    await Future<void>.delayed(mockRepositoryLatency);

    return const DeviceLocation(latitude: 35.681236, longitude: 139.767125);
  }
}
