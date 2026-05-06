import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/check_device_location_permission_use_case.dart';

void main() {
  group('正常系', () {
    test('Repository の permission 状態をそのまま返す', () async {
      final repository = FakeDeviceLocationRepository(
        permissionStatus: DeviceLocationPermissionStatus.whileInUse,
      );
      final useCase = CheckDeviceLocationPermissionUseCase(repository);

      final status = await useCase.execute();

      expect(status, DeviceLocationPermissionStatus.whileInUse);
      expect(repository.checkPermissionCallCount, 1);
    });
  });

  group('異常系', () {
    test('Repository の例外を握り潰さない', () async {
      const exception = DeviceLocationException(
        reason: DeviceLocationFailureReason.unavailable,
        message: 'device location unavailable',
      );
      final repository = FakeDeviceLocationRepository(exception: exception);
      final useCase = CheckDeviceLocationPermissionUseCase(repository);

      await expectLater(useCase.execute(), throwsA(same(exception)));
      expect(repository.checkPermissionCallCount, 1);
    });
  });
}

final class FakeDeviceLocationRepository implements DeviceLocationRepository {
  FakeDeviceLocationRepository({this.permissionStatus, this.exception});

  final DeviceLocationPermissionStatus? permissionStatus;
  final Exception? exception;
  int checkPermissionCallCount = 0;

  @override
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission() async {
    checkPermissionCallCount += 1;

    final exception = this.exception;
    if (exception != null) {
      throw exception;
    }

    final permissionStatus = this.permissionStatus;
    if (permissionStatus == null) {
      throw StateError('permissionStatus is not set');
    }

    return permissionStatus;
  }

  @override
  Future<DeviceLocationPermissionStatus> requestDeviceLocationPermission() {
    throw UnimplementedError('requestDeviceLocationPermission is not used');
  }

  @override
  Future<DeviceLocation> fetchCurrentDeviceLocation() {
    throw UnimplementedError('fetchCurrentDeviceLocation is not used');
  }
}
