import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/request_device_location_permission_use_case.dart';

void main() {
  group('正常系', () {
    test('repository の requestDeviceLocationPermission を呼び結果を返す', () async {
      final repository = FakeDeviceLocationRepository(
        permissionStatus: DeviceLocationPermissionStatus.whileInUse,
      );
      final useCase = RequestDeviceLocationPermissionUseCase(repository);

      final status = await useCase.execute();

      expect(status, DeviceLocationPermissionStatus.whileInUse);
      expect(repository.requestPermissionCallCount, 1);
    });
  });

  group('異常系', () {
    test('repository の例外をそのまま伝搬する', () async {
      const exception = DeviceLocationException(
        reason: DeviceLocationFailureReason.unavailable,
        message: 'device location unavailable',
      );
      final repository = FakeDeviceLocationRepository(exception: exception);
      final useCase = RequestDeviceLocationPermissionUseCase(repository);

      expect(useCase.execute(), throwsA(same(exception)));
    });
  });
}

final class FakeDeviceLocationRepository implements DeviceLocationRepository {
  FakeDeviceLocationRepository({this.permissionStatus, this.exception});

  final DeviceLocationPermissionStatus? permissionStatus;
  final Exception? exception;
  int requestPermissionCallCount = 0;

  @override
  Future<DeviceLocationPermissionStatus>
  requestDeviceLocationPermission() async {
    requestPermissionCallCount += 1;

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
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission() {
    throw UnimplementedError('checkDeviceLocationPermission is not used');
  }

  @override
  Future<DeviceLocation> fetchCurrentDeviceLocation() {
    throw UnimplementedError('fetchCurrentDeviceLocation is not used');
  }
}
