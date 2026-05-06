import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/buddy_card_action_providers.dart';

void main() {
  group('CreateMyInviteCodeAction', () {
    group('正常系', () {
      test('permission OK の場合だけ現在地取得へ進める', () async {
        final container = _createContainer(
          deviceLocationRepository: FakeDeviceLocationRepository(
            permissionStatus: DeviceLocationPermissionStatus.whileInUse,
          ),
        );
        addTearDown(container.dispose);
        final subscription = _keepAlive(
          container,
          createMyInviteCodeActionProvider,
        );
        addTearDown(subscription.close);

        final result = await container
            .read(createMyInviteCodeActionProvider.notifier)
            .canFetchCurrentLocation();

        expect(result, isTrue);
      });

      test('permission denied は初回リクエストへ進める', () async {
        final container = _createContainer(
          deviceLocationRepository: FakeDeviceLocationRepository(
            permissionStatus: DeviceLocationPermissionStatus.denied,
          ),
        );
        addTearDown(container.dispose);
        final subscription = _keepAlive(
          container,
          createMyInviteCodeActionProvider,
        );
        addTearDown(subscription.close);

        final result = await container
            .read(createMyInviteCodeActionProvider.notifier)
            .canFetchCurrentLocation();

        expect(result, isTrue);
      });

      test('現在地を取得して招待コードを発行する', () async {
        final buddyRepository = FakeBuddyRepository(inviteCode: _inviteCode);
        final deviceLocationRepository = FakeDeviceLocationRepository(
          locations: const [_location],
        );
        final container = _createContainer(
          buddyRepository: buddyRepository,
          deviceLocationRepository: deviceLocationRepository,
        );
        addTearDown(container.dispose);
        final subscription = _keepAlive(
          container,
          createMyInviteCodeActionProvider,
        );
        addTearDown(subscription.close);

        final result = await container
            .read(createMyInviteCodeActionProvider.notifier)
            .run();

        expect(result, _inviteCode);
        expect(
          container.read(createMyInviteCodeActionProvider).asData?.value,
          _inviteCode,
        );
        expect(deviceLocationRepository.fetchCallCount, 1);
        expect(buddyRepository.createInviteLocations, const [_location]);
      });
    });

    group('異常系', () {
      test('permission NG の場合は現在地取得へ進めない', () async {
        final container = _createContainer(
          deviceLocationRepository: FakeDeviceLocationRepository(
            permissionStatus: DeviceLocationPermissionStatus.deniedForever,
          ),
        );
        addTearDown(container.dispose);
        final subscription = _keepAlive(
          container,
          createMyInviteCodeActionProvider,
        );
        addTearDown(subscription.close);

        final result = await container
            .read(createMyInviteCodeActionProvider.notifier)
            .canFetchCurrentLocation();

        expect(result, isFalse);
      });

      test('現在地取得に失敗した場合は招待コードを発行しない', () async {
        const exception = DeviceLocationException(
          reason: DeviceLocationFailureReason.unavailable,
          message: 'device location unavailable',
        );
        final buddyRepository = FakeBuddyRepository(inviteCode: _inviteCode);
        final container = _createContainer(
          buddyRepository: buddyRepository,
          deviceLocationRepository: FakeDeviceLocationRepository(
            fetchException: exception,
          ),
        );
        addTearDown(container.dispose);
        final subscription = _keepAlive(
          container,
          createMyInviteCodeActionProvider,
        );
        addTearDown(subscription.close);

        final result = await container
            .read(createMyInviteCodeActionProvider.notifier)
            .run();

        expect(result, isNull);
        expect(
          container.read(createMyInviteCodeActionProvider).asError?.error,
          same(exception),
        );
        expect(buddyRepository.createInviteLocations, isEmpty);
      });
    });
  });

  group('CreateBuddyByInviteCodeAction', () {
    group('正常系', () {
      test('permission denied は初回リクエストへ進める', () async {
        final container = _createContainer(
          deviceLocationRepository: FakeDeviceLocationRepository(
            permissionStatus: DeviceLocationPermissionStatus.denied,
          ),
        );
        addTearDown(container.dispose);
        final subscription = _keepAlive(
          container,
          createBuddyByInviteCodeActionProvider,
        );
        addTearDown(subscription.close);

        final result = await container
            .read(createBuddyByInviteCodeActionProvider.notifier)
            .canFetchCurrentLocation();

        expect(result, isTrue);
      });

      test('現在地を取得して招待コードでバディを作成する', () async {
        final buddyRepository = FakeBuddyRepository(createdBuddy: _buddyInfo);
        final deviceLocationRepository = FakeDeviceLocationRepository(
          locations: const [_location],
        );
        final container = _createContainer(
          buddyRepository: buddyRepository,
          deviceLocationRepository: deviceLocationRepository,
        );
        addTearDown(container.dispose);
        final subscription = _keepAlive(
          container,
          createBuddyByInviteCodeActionProvider,
        );
        addTearDown(subscription.close);

        final result = await container
            .read(createBuddyByInviteCodeActionProvider.notifier)
            .run(code: 'FCBB2E');

        expect(result, _buddyInfo);
        expect(deviceLocationRepository.fetchCallCount, 1);
        expect(buddyRepository.createBuddyCodes, ['FCBB2E']);
        expect(buddyRepository.createBuddyLocations, const [_location]);
      });
    });

    group('異常系', () {
      test('バディ作成失敗時は error state にする', () async {
        const exception = DomainException(message: 'buddy failed');
        final container = _createContainer(
          buddyRepository: FakeBuddyRepository(
            createdBuddy: _buddyInfo,
            createBuddyException: exception,
          ),
          deviceLocationRepository: FakeDeviceLocationRepository(
            locations: const [_location],
          ),
        );
        addTearDown(container.dispose);
        final subscription = _keepAlive(
          container,
          createBuddyByInviteCodeActionProvider,
        );
        addTearDown(subscription.close);

        final result = await container
            .read(createBuddyByInviteCodeActionProvider.notifier)
            .run(code: 'FCBB2E');

        expect(result, isNull);
        expect(
          container.read(createBuddyByInviteCodeActionProvider).asError?.error,
          same(exception),
        );
      });
    });
  });

  group('DeleteMyBuddyAction', () {
    group('正常系', () {
      test('バディ解除 use case を実行する', () async {
        final buddyRepository = FakeBuddyRepository();
        final container = _createContainer(buddyRepository: buddyRepository);
        addTearDown(container.dispose);
        final subscription = _keepAlive(container, deleteMyBuddyActionProvider);
        addTearDown(subscription.close);

        final result = await container
            .read(deleteMyBuddyActionProvider.notifier)
            .run();

        expect(result, isTrue);
        expect(buddyRepository.deleteCallCount, 1);
      });
    });

    group('異常系', () {
      test('バディ解除失敗時は error state にする', () async {
        const exception = NetworkException(message: 'delete failed');
        final buddyRepository = FakeBuddyRepository(deleteException: exception);
        final container = _createContainer(buddyRepository: buddyRepository);
        addTearDown(container.dispose);
        final subscription = _keepAlive(container, deleteMyBuddyActionProvider);
        addTearDown(subscription.close);

        final result = await container
            .read(deleteMyBuddyActionProvider.notifier)
            .run();

        expect(result, isFalse);
        expect(
          container.read(deleteMyBuddyActionProvider).asError?.error,
          same(exception),
        );
      });
    });
  });
}

ProviderContainer _createContainer({
  BuddyRepository? buddyRepository,
  DeviceLocationRepository? deviceLocationRepository,
}) {
  return ProviderContainer(
    overrides: [
      buddyRepositoryProvider.overrideWithValue(
        buddyRepository ?? FakeBuddyRepository(),
      ),
      deviceLocationRepositoryProvider.overrideWithValue(
        deviceLocationRepository ?? FakeDeviceLocationRepository(),
      ),
    ],
  );
}

ProviderSubscription<AsyncValue<T>> _keepAlive<T>(
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider,
) {
  return container.listen(provider, (_, _) {}, fireImmediately: true);
}

final class FakeBuddyRepository implements BuddyRepository {
  FakeBuddyRepository({
    BuddyInviteCode? inviteCode,
    this.createdBuddy = _buddyInfo,
    this.createInviteException,
    this.createBuddyException,
    this.deleteException,
  }) : inviteCode = inviteCode ?? _inviteCode;

  final BuddyInviteCode inviteCode;
  final BuddyInfo createdBuddy;
  final Exception? createInviteException;
  final Exception? createBuddyException;
  final Exception? deleteException;
  final List<DeviceLocation> createInviteLocations = [];
  final List<String> createBuddyCodes = [];
  final List<DeviceLocation> createBuddyLocations = [];
  int deleteCallCount = 0;

  @override
  Future<BuddyInviteCode> createMyInviteCode({
    required DeviceLocation location,
  }) async {
    createInviteLocations.add(location);
    final exception = createInviteException;
    if (exception != null) {
      throw exception;
    }

    return inviteCode;
  }

  @override
  Future<BuddyInfo> createBuddyByInviteCode({
    required String code,
    required DeviceLocation location,
  }) async {
    createBuddyCodes.add(code);
    createBuddyLocations.add(location);
    final exception = createBuddyException;
    if (exception != null) {
      throw exception;
    }

    return createdBuddy;
  }

  @override
  Future<void> deleteMyBuddy() async {
    deleteCallCount += 1;
    final exception = deleteException;
    if (exception != null) {
      throw exception;
    }
  }
}

final class FakeDeviceLocationRepository implements DeviceLocationRepository {
  FakeDeviceLocationRepository({
    this.permissionStatus = DeviceLocationPermissionStatus.whileInUse,
    this.locations = const [_location],
    this.permissionException,
    this.fetchException,
  });

  final DeviceLocationPermissionStatus permissionStatus;
  final List<DeviceLocation> locations;
  final Exception? permissionException;
  final Exception? fetchException;
  int checkCallCount = 0;
  int fetchCallCount = 0;

  @override
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission() async {
    checkCallCount += 1;
    final exception = permissionException;
    if (exception != null) {
      throw exception;
    }

    return permissionStatus;
  }

  @override
  Future<DeviceLocationPermissionStatus>
  requestDeviceLocationPermission() async {
    return permissionStatus;
  }

  @override
  Future<DeviceLocation> fetchCurrentDeviceLocation() async {
    fetchCallCount += 1;
    final exception = fetchException;
    if (exception != null) {
      throw exception;
    }
    if (fetchCallCount > locations.length) {
      throw StateError('location is not set');
    }

    return locations[fetchCallCount - 1];
  }
}

const _location = DeviceLocation(latitude: 35.0, longitude: 139.0);
const _buddyInfo = BuddyInfo(buddyId: 'buddy-1', buddyUserId: 'user-2');
final _inviteCode = BuddyInviteCode(
  code: 'FCBB2E',
  expiresAt: DateTime.utc(2027, 5, 1, 12),
);
