import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/create_buddy_by_invite_code_with_current_location_use_case.dart';

void main() {
  group('正常系', () {
    test('現在地を取得してから取得した現在地でバディを作成する', () async {
      const buddy = BuddyInfo(buddyId: 'buddy-1', buddyUserId: 'user-2');
      const location = DeviceLocation(latitude: 35.0, longitude: 139.0);
      final buddyRepository = FakeBuddyRepository(createBuddyResult: buddy);
      final deviceLocationRepository = FakeDeviceLocationRepository(
        locations: [location],
      );
      final useCase = CreateBuddyByInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );

      final result = await useCase.execute(code: 'FCBB2E');

      expect(result, buddy);
      expect(deviceLocationRepository.fetchCallCount, 1);
      expect(buddyRepository.createBuddyCallCount, 1);
      expect(buddyRepository.createBuddyCodes, ['FCBB2E']);
      expect(buddyRepository.createBuddyLocations, [location]);
    });

    test('execute ごとに現在地を取り直してバディ作成に使う', () async {
      const buddy = BuddyInfo(buddyId: 'buddy-1', buddyUserId: 'user-2');
      const firstLocation = DeviceLocation(latitude: 35.0, longitude: 139.0);
      const secondLocation = DeviceLocation(latitude: 36.0, longitude: 140.0);
      final buddyRepository = FakeBuddyRepository(createBuddyResult: buddy);
      final deviceLocationRepository = FakeDeviceLocationRepository(
        locations: [firstLocation, secondLocation],
      );
      final useCase = CreateBuddyByInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );

      await useCase.execute(code: 'FCBB2E');
      await useCase.execute(code: 'A1B2C3');

      expect(deviceLocationRepository.fetchCallCount, 2);
      expect(buddyRepository.createBuddyCallCount, 2);
      expect(buddyRepository.createBuddyCodes, ['FCBB2E', 'A1B2C3']);
      expect(buddyRepository.createBuddyLocations, [
        firstLocation,
        secondLocation,
      ]);
    });
  });

  group('異常系', () {
    test('現在地取得に失敗した場合はバディを作成せず例外を伝搬する', () async {
      const exception = DeviceLocationException(
        reason: DeviceLocationFailureReason.unavailable,
        message: 'device location unavailable',
      );
      final buddyRepository = FakeBuddyRepository(
        createBuddyResult: const BuddyInfo(
          buddyId: 'buddy-1',
          buddyUserId: 'user-2',
        ),
      );
      final deviceLocationRepository = FakeDeviceLocationRepository(
        exception: exception,
      );
      final useCase = CreateBuddyByInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );

      await expectLater(
        useCase.execute(code: 'FCBB2E'),
        throwsA(same(exception)),
      );
      expect(deviceLocationRepository.fetchCallCount, 1);
      expect(buddyRepository.createBuddyCallCount, 0);
    });

    test('バディ作成に失敗した場合は例外を伝搬する', () async {
      const exception = DomainException(message: 'buddy creation failed');
      const location = DeviceLocation(latitude: 35.0, longitude: 139.0);
      final buddyRepository = FakeBuddyRepository(
        createBuddyResult: const BuddyInfo(
          buddyId: 'buddy-1',
          buddyUserId: 'user-2',
        ),
        createBuddyException: exception,
      );
      final deviceLocationRepository = FakeDeviceLocationRepository(
        locations: [location],
      );
      final useCase = CreateBuddyByInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );

      await expectLater(
        useCase.execute(code: 'FCBB2E'),
        throwsA(same(exception)),
      );
      expect(deviceLocationRepository.fetchCallCount, 1);
      expect(buddyRepository.createBuddyCallCount, 1);
      expect(buddyRepository.createBuddyCodes, ['FCBB2E']);
      expect(buddyRepository.createBuddyLocations, [location]);
    });
  });
}

final class FakeBuddyRepository implements BuddyRepository {
  FakeBuddyRepository({
    required this.createBuddyResult,
    this.createBuddyException,
  });

  final BuddyInfo createBuddyResult;
  final Exception? createBuddyException;
  final List<String> createBuddyCodes = [];
  final List<DeviceLocation> createBuddyLocations = [];
  int createBuddyCallCount = 0;

  @override
  Future<BuddyInviteCode> createMyInviteCode({
    required DeviceLocation location,
  }) {
    throw UnimplementedError('createMyInviteCode is not used in this test');
  }

  @override
  Future<BuddyInfo> createBuddyByInviteCode({
    required String code,
    required DeviceLocation location,
  }) async {
    createBuddyCallCount += 1;
    createBuddyCodes.add(code);
    createBuddyLocations.add(location);

    final exception = createBuddyException;
    if (exception != null) {
      throw exception;
    }

    return createBuddyResult;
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
