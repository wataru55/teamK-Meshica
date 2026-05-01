// ignore_for_file: close_sinks

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/buddy_view_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/buddy_view_state.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([
  MockSpec<UserActivityStatusRepository>(),
  MockSpec<ProfileRepository>(),
])
import 'buddy_view_controller_test.mocks.dart';

void main() {
  group('BuddyViewController', () {
    late MockUserActivityStatusRepository userActivityStatusRepository;
    late MockProfileRepository profileRepository;
    late ProviderContainer container;

    setUp(() {
      userActivityStatusRepository = MockUserActivityStatusRepository();
      profileRepository = MockProfileRepository();
      when(userActivityStatusRepository.watchMyBuddy()).thenAnswer(
        (_) => const Stream<MyBuddy>.empty(),
      );
      container = ProviderContainer(
        overrides: [
          userActivityStatusRepositoryProvider.overrideWithValue(
            userActivityStatusRepository,
          ),
          profileRepositoryProvider.overrideWithValue(profileRepository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    group('正常系', () {
      test('linked buddy の profile を取得して state に join する', () async {
        final buddyController = _stubBuddyStream(userActivityStatusRepository);
        when(
          profileRepository.getUserProfile(userId: _buddyUserId),
        ).thenAnswer((_) async => _buddyProfile);
        final provider = buddyViewControllerProvider(
          initialBuddy: const MyBuddy.success(buddy: _buddyInfo),
        );
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        buddyController.add(const MyBuddy.success(buddy: _buddyInfo));

        await _waitForBuddyState(
          container,
          provider,
          (state) => state.profile == _buddyProfile,
        );

        final state = container.read(provider);
        expect(state.isLinked, isTrue);
        expect(state.profile, _buddyProfile);
        expect(state.isProfileLoading, isFalse);
        expect(state.hasProfileError, isFalse);
        verify(
          profileRepository.getUserProfile(userId: _buddyUserId),
        ).called(1);
      });

      test('同じ buddyUserId の後続 event では profile を再取得しない', () async {
        final buddyController = StreamController<MyBuddy>();
        when(
          userActivityStatusRepository.watchMyBuddy(),
        ).thenAnswer((_) => buddyController.stream);
        addTearDown(buddyController.close);
        when(
          profileRepository.getUserProfile(userId: _buddyUserId),
        ).thenAnswer((_) async => _buddyProfile);
        final provider = buddyViewControllerProvider(
          initialBuddy: const MyBuddy.success(buddy: _buddyInfo),
        );
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        buddyController.add(const MyBuddy.success(buddy: _buddyInfo));
        await _waitForBuddyState(
          container,
          provider,
          (state) => state.profile == _buddyProfile,
        );

        buddyController.add(const MyBuddy.success(buddy: _buddyInfo));
        await Future<void>.delayed(const Duration(milliseconds: 10));

        verify(
          profileRepository.getUserProfile(userId: _buddyUserId),
        ).called(1);
      });

      test('buddy stream が完了しても自動再接続後に更新を再開する', () async {
        final firstBuddyController = StreamController<MyBuddy>();
        final secondBuddyController = StreamController<MyBuddy>();
        var watchCount = 0;
        when(userActivityStatusRepository.watchMyBuddy()).thenAnswer((_) {
          watchCount += 1;
          return watchCount == 1
              ? firstBuddyController.stream
              : secondBuddyController.stream;
        });
        _closeBuddyControllerOnTearDown(firstBuddyController);
        _closeBuddyControllerOnTearDown(secondBuddyController);
        when(
          profileRepository.getUserProfile(userId: _buddyUserId),
        ).thenAnswer((_) async => _buddyProfile);
        final provider = buddyViewControllerProvider(
          initialBuddy: const MyBuddy.none(),
        );
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);

        await firstBuddyController.close();
        await Future<void>.delayed(
          const Duration(seconds: 1, milliseconds: 50),
        );
        secondBuddyController.add(const MyBuddy.success(buddy: _buddyInfo));
        await _waitForBuddyState(
          container,
          provider,
          (state) => state.profile == _buddyProfile,
        );

        final state = container.read(provider);
        expect(state.isLinked, isTrue);
        expect(state.profile, _buddyProfile);
        verify(userActivityStatusRepository.watchMyBuddy()).called(2);
        verify(
          profileRepository.getUserProfile(userId: _buddyUserId),
        ).called(1);
      });
    });

    group('異常系', () {
      test('profile 取得失敗時も linked state を維持して profile error にする', () async {
        final buddyController = _stubBuddyStream(userActivityStatusRepository);
        when(profileRepository.getUserProfile(userId: _buddyUserId)).thenThrow(
          const NetworkException(message: 'profile failed'),
        );
        final provider = buddyViewControllerProvider(
          initialBuddy: const MyBuddy.success(buddy: _buddyInfo),
        );
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        buddyController.add(const MyBuddy.success(buddy: _buddyInfo));

        await _waitForBuddyState(
          container,
          provider,
          (state) => state.hasProfileError,
        );

        final state = container.read(provider);
        expect(state.isLinked, isTrue);
        expect(state.hasProfileError, isTrue);
        expect(state.isProfileLoading, isFalse);
      });

      test('buddy stream error は contract error として state に保持する', () async {
        final buddyController = StreamController<MyBuddy>();
        when(
          userActivityStatusRepository.watchMyBuddy(),
        ).thenAnswer((_) => buddyController.stream);
        addTearDown(buddyController.close);
        final provider = buddyViewControllerProvider(
          initialBuddy: const MyBuddy.none(),
        );
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);

        buddyController.addError(
          const ValidationException(message: 'invalid buddy contract'),
        );
        await _waitForBuddyState(
          container,
          provider,
          (state) => state.hasContractError,
        );

        final state = container.read(provider);
        expect(state.isUnlinked, isTrue);
        expect(state.hasContractError, isTrue);
      });

      test('buddy stream error 後に完了したら再接続して更新を再開する', () async {
        final firstBuddyController = StreamController<MyBuddy>();
        final secondBuddyController = StreamController<MyBuddy>();
        var watchCount = 0;
        when(userActivityStatusRepository.watchMyBuddy()).thenAnswer((_) {
          watchCount += 1;
          return watchCount == 1
              ? firstBuddyController.stream
              : secondBuddyController.stream;
        });
        _closeBuddyControllerOnTearDown(firstBuddyController);
        _closeBuddyControllerOnTearDown(secondBuddyController);
        when(
          profileRepository.getUserProfile(userId: _buddyUserId),
        ).thenAnswer((_) async => _buddyProfile);
        final provider = buddyViewControllerProvider(
          initialBuddy: const MyBuddy.none(),
        );
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);

        firstBuddyController.addError(
          const ValidationException(message: 'invalid buddy contract'),
        );
        await _waitForBuddyState(
          container,
          provider,
          (state) => state.hasContractError,
        );
        await firstBuddyController.close();
        await Future<void>.delayed(
          const Duration(seconds: 1, milliseconds: 50),
        );
        secondBuddyController.add(const MyBuddy.success(buddy: _buddyInfo));
        await _waitForBuddyState(
          container,
          provider,
          (state) => state.profile == _buddyProfile,
        );

        final state = container.read(provider);
        expect(state.isLinked, isTrue);
        expect(state.profile, _buddyProfile);
        expect(state.hasContractError, isTrue);
        verify(userActivityStatusRepository.watchMyBuddy()).called(2);
      });
    });
  });
}

ProviderSubscription<BuddyViewState> _keepAliveController(
  ProviderContainer container,
  BuddyViewControllerProvider provider,
) {
  return container.listen(provider, (_, _) {}, fireImmediately: true);
}

Future<void> _waitForBuddyState(
  ProviderContainer container,
  BuddyViewControllerProvider provider,
  bool Function(BuddyViewState state) matcher,
) async {
  for (var i = 0; i < 100; i++) {
    final currentState = container.read(provider);
    if (matcher(currentState)) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  fail('Timed out waiting for buddy view controller state.');
}

StreamController<MyBuddy> _stubBuddyStream(
  MockUserActivityStatusRepository repository,
) {
  final controller = StreamController<MyBuddy>();
  when(repository.watchMyBuddy()).thenAnswer((_) => controller.stream);
  _closeBuddyControllerOnTearDown(controller);
  return controller;
}

void _closeBuddyControllerOnTearDown(StreamController<MyBuddy> controller) {
  addTearDown(() async {
    if (!controller.isClosed) {
      await controller.close();
    }
  });
}

const _buddyUserId = 'buddy-user-1';

const _buddyInfo = BuddyInfo(
  buddyId: 'buddy-relationship-1',
  buddyUserId: _buddyUserId,
);

const _buddyProfile = Profile(
  userId: _buddyUserId,
  name: '佐藤 花子',
  organization: OrganizationModel(id: 'org-1', name: 'Creative Center'),
  isLoginUser: false,
);
