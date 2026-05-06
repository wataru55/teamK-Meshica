import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/fetch_current_device_location_use_case.dart';

void main() {
  group('正常系', () {
    test('Repository の現在地取得結果をそのまま返す', () async {
      final repository = FakeDeviceLocationRepository(
        result: const DeviceLocation(
          latitude: 35.681236,
          longitude: 139.767125,
        ),
      );
      final useCase = FetchCurrentDeviceLocationUseCase(repository);

      final location = await useCase.execute();

      expect(
        location,
        const DeviceLocation(latitude: 35.681236, longitude: 139.767125),
      );
      expect(repository.callCount, 1);
    });
  });

  group('異常系', () {
    test('Repository の例外を握り潰さない', () async {
      const exception = DeviceLocationException(
        reason: DeviceLocationFailureReason.unavailable,
        message: 'device location unavailable',
      );
      final repository = FakeDeviceLocationRepository(exception: exception);
      final useCase = FetchCurrentDeviceLocationUseCase(repository);

      await expectLater(useCase.execute(), throwsA(same(exception)));
      expect(repository.callCount, 1);
    });
  });
}

final class FakeDeviceLocationRepository implements DeviceLocationRepository {
  FakeDeviceLocationRepository({this.result, this.exception});

  final DeviceLocation? result;
  final Exception? exception;
  int callCount = 0;

  @override
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission() {
    throw UnimplementedError('checkDeviceLocationPermission is not used');
  }

  @override
  Future<DeviceLocationPermissionStatus> requestDeviceLocationPermission() {
    throw UnimplementedError('requestDeviceLocationPermission is not used');
  }

  @override
  Future<DeviceLocation> fetchCurrentDeviceLocation() async {
    callCount += 1;

    final exception = this.exception;
    if (exception != null) {
      throw exception;
    }

    final result = this.result;
    if (result == null) {
      throw StateError('result is not set');
    }

    return result;
  }
}
