import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/home/ui/home_page.dart';

import '../../../test_i18n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomePage buddy actions', () {
    testWidgets('permission NG では招待コード dialog を開かず SnackBar を表示する', (
      tester,
    ) async {
      final userActivityStatusRepository = FakeUserActivityStatusRepository();
      final deviceLocationRepository = FakeDeviceLocationRepository(
        permissionStatus: DeviceLocationPermissionStatus.deniedForever,
      );
      addTearDown(userActivityStatusRepository.dispose);

      await _pumpHomePage(
        tester,
        userActivityStatusRepository: userActivityStatusRepository,
        deviceLocationRepository: deviceLocationRepository,
      );
      userActivityStatusRepository.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _settleHome(tester);

      await tester.tap(find.text(t.home.buddy.inviteCode.showButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text(t.home.buddy.locationPermissionRequired),
        findsOneWidget,
      );
      expect(find.text(t.home.buddy.inviteCode.title), findsNothing);
      expect(deviceLocationRepository.checkCallCount, 1);
    });

    testWidgets('permission denied では初回リクエストへ進める', (tester) async {
      final userActivityStatusRepository = FakeUserActivityStatusRepository();
      final buddyRepository = FakeBuddyRepository(inviteCode: _inviteCode);
      final deviceLocationRepository = FakeDeviceLocationRepository(
        permissionStatus: DeviceLocationPermissionStatus.denied,
        locations: const [_location],
      );
      addTearDown(userActivityStatusRepository.dispose);

      await _pumpHomePage(
        tester,
        userActivityStatusRepository: userActivityStatusRepository,
        buddyRepository: buddyRepository,
        deviceLocationRepository: deviceLocationRepository,
      );
      userActivityStatusRepository.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _settleHome(tester);

      await tester.tap(find.text(t.home.buddy.inviteCode.showButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();

      expect(find.text(t.home.buddy.locationPermissionRequired), findsNothing);
      expect(find.text(t.home.buddy.inviteCode.title), findsOneWidget);
      expect(find.text(_inviteCode.code), findsOneWidget);
      expect(deviceLocationRepository.checkCallCount, 1);
      expect(deviceLocationRepository.fetchCallCount, 1);
      expect(buddyRepository.createInviteLocations, const [_location]);
    });

    testWidgets('招待コード発行成功時に raw code と期限を表示する', (tester) async {
      final userActivityStatusRepository = FakeUserActivityStatusRepository();
      final buddyRepository = FakeBuddyRepository(inviteCode: _inviteCode);
      final deviceLocationRepository = FakeDeviceLocationRepository(
        locations: const [_location],
      );
      addTearDown(userActivityStatusRepository.dispose);

      await _pumpHomePage(
        tester,
        userActivityStatusRepository: userActivityStatusRepository,
        buddyRepository: buddyRepository,
        deviceLocationRepository: deviceLocationRepository,
      );
      userActivityStatusRepository.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _settleHome(tester);

      await tester.tap(find.text(t.home.buddy.inviteCode.showButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();

      expect(find.text(t.home.buddy.inviteCode.title), findsOneWidget);
      expect(find.text(_inviteCode.code), findsOneWidget);
      expect(find.textContaining('有効期限'), findsOneWidget);
      expect(deviceLocationRepository.fetchCallCount, 1);
      expect(buddyRepository.createInviteLocations, const [_location]);
    });

    testWidgets('招待コード入力成功時に送信して dialog を閉じる', (tester) async {
      final userActivityStatusRepository = FakeUserActivityStatusRepository();
      final buddyRepository = FakeBuddyRepository(createdBuddy: _buddyInfo);
      final deviceLocationRepository = FakeDeviceLocationRepository(
        locations: const [_location],
      );
      addTearDown(userActivityStatusRepository.dispose);

      await _pumpHomePage(
        tester,
        userActivityStatusRepository: userActivityStatusRepository,
        buddyRepository: buddyRepository,
        deviceLocationRepository: deviceLocationRepository,
      );
      userActivityStatusRepository.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _settleHome(tester);

      await tester.tap(find.text(t.home.buddy.inviteCodeInput.openButton));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextFormField, t.home.buddy.inviteCodeInput.hint),
        'fcbb2e',
      );
      await tester.tap(find.text(t.home.buddy.inviteCodeInput.submit));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();

      expect(find.text(t.home.buddy.inviteCodeInput.title), findsNothing);
      expect(find.text(t.home.buddy.inviteCode.showButton), findsOneWidget);
      expect(buddyRepository.createBuddyCodes, ['FCBB2E']);
      expect(buddyRepository.createBuddyLocations, const [_location]);
    });

    testWidgets('バディ解除成功時は local state を未連携へ更新しない', (tester) async {
      final userActivityStatusRepository = FakeUserActivityStatusRepository();
      final buddyRepository = FakeBuddyRepository();
      addTearDown(userActivityStatusRepository.dispose);

      await _pumpHomePage(
        tester,
        userActivityStatusRepository: userActivityStatusRepository,
        buddyRepository: buddyRepository,
      );
      userActivityStatusRepository.add(
        const UserActivityStatus(
          matchmakingStatus: MatchmakingStatus.none,
          myBuddy: MyBuddy.success(buddy: _buddyInfo),
        ),
      );
      await _settleHome(tester);

      await tester.tap(find.text(t.home.buddy.unlink));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(t.home.buddy.unlink).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));

      expect(buddyRepository.deleteCallCount, 1);
      expect(find.text(t.home.buddy.linkedLabel), findsOneWidget);
      expect(find.text(t.home.buddy.inviteCode.showButton), findsNothing);
    });

    testWidgets('バディ解除失敗時は error SnackBar を表示する', (tester) async {
      final userActivityStatusRepository = FakeUserActivityStatusRepository();
      final buddyRepository = FakeBuddyRepository(
        deleteException: const NetworkException(message: 'delete failed'),
      );
      addTearDown(userActivityStatusRepository.dispose);

      await _pumpHomePage(
        tester,
        userActivityStatusRepository: userActivityStatusRepository,
        buddyRepository: buddyRepository,
      );
      userActivityStatusRepository.add(
        const UserActivityStatus(
          matchmakingStatus: MatchmakingStatus.none,
          myBuddy: MyBuddy.success(buddy: _buddyInfo),
        ),
      );
      await _settleHome(tester);

      await tester.tap(find.text(t.home.buddy.unlink));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(t.home.buddy.unlink).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(t.home.buddy.unlinkFailed), findsOneWidget);
      expect(find.text(t.home.buddy.unlinkConfirm.title), findsOneWidget);
    });
  });
}

Future<void> _pumpHomePage(
  WidgetTester tester, {
  required FakeUserActivityStatusRepository userActivityStatusRepository,
  BuddyRepository? buddyRepository,
  DeviceLocationRepository? deviceLocationRepository,
}) {
  return tester.pumpWidget(
    buildLocalizedTestApp(
      overrides: [
        userActivityStatusRepositoryProvider.overrideWithValue(
          userActivityStatusRepository,
        ),
        overallMatchingStatusRepositoryProvider.overrideWithValue(
          FakeOverallMatchingStatusRepository(),
        ),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        buddyRepositoryProvider.overrideWithValue(
          buddyRepository ?? FakeBuddyRepository(),
        ),
        deviceLocationRepositoryProvider.overrideWithValue(
          deviceLocationRepository ?? FakeDeviceLocationRepository(),
        ),
      ],
      child: const HomePage(),
    ),
  );
}

Future<void> _settleHome(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

final class FakeUserActivityStatusRepository
    implements UserActivityStatusRepository {
  final _activityController = StreamController<UserActivityStatus>();

  void add(UserActivityStatus status) => _activityController.add(status);

  void dispose() => _activityController.close();

  @override
  Future<UserActivityStatus> getMyActivityStatus() {
    throw UnimplementedError('getMyActivityStatus is not used in this test');
  }

  @override
  Stream<UserActivityStatus> watchMyActivityStatus() {
    return _activityController.stream;
  }

  @override
  Stream<MyBuddy> watchMyBuddy() {
    return const Stream<MyBuddy>.empty();
  }
}

final class FakeOverallMatchingStatusRepository
    implements OverallMatchingStatusRepository {
  @override
  Stream<OverallMatchingStatus> watchOverallMatchingStatus() {
    return Stream.value(
      OverallMatchingStatus(
        waitingUserCount: 248,
        lastUpdatedAt: DateTime(2026, 4, 23, 12, 34),
      ),
    );
  }
}

final class FakeProfileRepository implements ProfileRepository {
  @override
  Future<Profile> getUserProfile({required String userId}) async {
    return _buddyProfile;
  }

  @override
  Future<Profile> updateMyProfile(ProfileUpdateInput input) {
    throw UnimplementedError('updateMyProfile is not used in this test');
  }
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
  });

  final DeviceLocationPermissionStatus permissionStatus;
  final List<DeviceLocation> locations;
  int checkCallCount = 0;
  int fetchCallCount = 0;

  @override
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission() async {
    checkCallCount += 1;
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
    if (fetchCallCount > locations.length) {
      throw StateError('location is not set');
    }

    return locations[fetchCallCount - 1];
  }
}

const _location = DeviceLocation(latitude: 35.0, longitude: 139.0);
const _buddyInfo = BuddyInfo(
  buddyId: 'buddy-relationship-1',
  buddyUserId: _buddyUserId,
);
final _inviteCode = BuddyInviteCode(
  code: 'FCBB2E',
  expiresAt: DateTime.utc(2027, 5, 1, 12),
);
const _buddyUserId = 'buddy-user-1';
const _buddyProfile = Profile(
  userId: _buddyUserId,
  name: '佐藤 花子',
  organization: OrganizationModel(id: 'org-1', name: 'Creative Center'),
  isLoginUser: false,
);
