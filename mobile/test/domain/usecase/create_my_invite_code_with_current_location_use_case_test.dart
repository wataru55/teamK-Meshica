import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/create_my_invite_code_with_current_location_use_case.dart';

void main() {
  group('正常系', () {
    test('現在地を取得してから取得した現在地で招待コードを発行する', () async {
      final expiresAt = DateTime.utc(2026, 4, 30, 12);
      const location = DeviceLocation(latitude: 35.0, longitude: 139.0);
      final buddyRepository = FakeBuddyRepository(
        createMyInviteCodeResult: BuddyInviteCode(
          code: 'FCBB2E',
          expiresAt: expiresAt,
        ),
      );
      final deviceLocationRepository = FakeDeviceLocationRepository(
        locations: [location],
      );
      final useCase = CreateMyInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );

      final result = await useCase.execute();

      expect(result, BuddyInviteCode(code: 'FCBB2E', expiresAt: expiresAt));
      expect(deviceLocationRepository.fetchCallCount, 1);
      expect(buddyRepository.createMyInviteCodeCallCount, 1);
      expect(buddyRepository.createMyInviteCodeLocations, [location]);
    });

    test('execute ごとに現在地を取り直して発行に使う', () async {
      final expiresAt = DateTime.utc(2026, 4, 30, 12);
      const firstLocation = DeviceLocation(latitude: 35.0, longitude: 139.0);
      const secondLocation = DeviceLocation(latitude: 36.0, longitude: 140.0);
      final buddyRepository = FakeBuddyRepository(
        createMyInviteCodeResult: BuddyInviteCode(
          code: 'FCBB2E',
          expiresAt: expiresAt,
        ),
      );
      final deviceLocationRepository = FakeDeviceLocationRepository(
        locations: [firstLocation, secondLocation],
      );
      final useCase = CreateMyInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );

      await useCase.execute();
      await useCase.execute();

      expect(deviceLocationRepository.fetchCallCount, 2);
      expect(buddyRepository.createMyInviteCodeCallCount, 2);
      expect(buddyRepository.createMyInviteCodeLocations, [
        firstLocation,
        secondLocation,
      ]);
    });
  });

  group('異常系', () {
    test('現在地取得に失敗した場合は招待コードを発行せず例外を伝搬する', () async {
      const exception = DeviceLocationException(
        reason: DeviceLocationFailureReason.unavailable,
        message: 'device location unavailable',
      );
      final buddyRepository = FakeBuddyRepository(
        createMyInviteCodeResult: BuddyInviteCode(
          code: 'FCBB2E',
          expiresAt: DateTime.utc(2026, 4, 30, 12),
        ),
      );
      final deviceLocationRepository = FakeDeviceLocationRepository(
        exception: exception,
      );
      final useCase = CreateMyInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );

      await expectLater(useCase.execute(), throwsA(same(exception)));
      expect(deviceLocationRepository.fetchCallCount, 1);
      expect(buddyRepository.createMyInviteCodeCallCount, 0);
    });

    test('招待コード発行に失敗した場合は例外を伝搬する', () async {
      const exception = ValidationException(message: 'invalid invite code');
      const location = DeviceLocation(latitude: 35.0, longitude: 139.0);
      final buddyRepository = FakeBuddyRepository(
        createMyInviteCodeResult: BuddyInviteCode(
          code: 'FCBB2E',
          expiresAt: DateTime.utc(2026, 4, 30, 12),
        ),
        createMyInviteCodeException: exception,
      );
      final deviceLocationRepository = FakeDeviceLocationRepository(
        locations: [location],
      );
      final useCase = CreateMyInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );

      await expectLater(useCase.execute(), throwsA(same(exception)));
      expect(deviceLocationRepository.fetchCallCount, 1);
      expect(buddyRepository.createMyInviteCodeCallCount, 1);
      expect(buddyRepository.createMyInviteCodeLocations, [location]);
    });
  });
}

final class FakeBuddyRepository implements BuddyRepository {
  FakeBuddyRepository({
    required this.createMyInviteCodeResult,
    this.createMyInviteCodeException,
  });

  final BuddyInviteCode createMyInviteCodeResult;
  final Exception? createMyInviteCodeException;
  final List<DeviceLocation> createMyInviteCodeLocations = [];
  int createMyInviteCodeCallCount = 0;

  @override
  Future<BuddyInviteCode> createMyInviteCode({
    required DeviceLocation location,
  }) async {
    createMyInviteCodeCallCount += 1;
    createMyInviteCodeLocations.add(location);

    final exception = createMyInviteCodeException;
    if (exception != null) {
      throw exception;
    }

    return createMyInviteCodeResult;
  }

  @override
  Future<BuddyInfo> createBuddyByInviteCode({
    required String code,
    required DeviceLocation location,
  }) {
    throw UnimplementedError(
      'createBuddyByInviteCode is not used in this test',
    );
  }

  @override
  Future<void> deleteMyBuddy() {
    throw UnimplementedError('deleteMyBuddy is not used in this test');
  }
}

final class FakeDeviceLocationRepository implements DeviceLocationRepository {
  FakeDeviceLocationRepository({this.locations = const [], this.exception});

  final List<DeviceLocation> locations;
  final Exception? exception;
  int fetchCallCount = 0;

  @override
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission() {
    throw UnimplementedError(
      'checkDeviceLocationPermission is not used in this test',
    );
  }

  @override
  Future<DeviceLocationPermissionStatus> requestDeviceLocationPermission() {
    throw UnimplementedError(
      'requestDeviceLocationPermission is not used in this test',
    );
  }

  @override
  Future<DeviceLocation> fetchCurrentDeviceLocation() async {
    fetchCallCount += 1;

    final exception = this.exception;
    if (exception != null) {
      throw exception;
    }

    if (fetchCallCount > locations.length) {
      throw StateError('location is not set');
    }

    return locations[fetchCallCount - 1];
  }
}
