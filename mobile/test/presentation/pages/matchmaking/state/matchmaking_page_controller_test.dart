import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/home_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_navigator.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/image_preload/avatar_image_preloader.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_avatar_url_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([
  MockSpec<MatchmakingSessionRepository>(),
  MockSpec<DeviceLocationRepository>(),
  MockSpec<UserActivityStatusRepository>(),
  MockSpec<OverallMatchingStatusRepository>(),
  MockSpec<AvatarImagePreloader>(),
])
import 'matchmaking_page_controller_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('正常系', () {
    test('build直後に startMatchmaking を1回だけ開始する', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await _flushAsyncTasks();

      verify(repository.startMatchmaking(_deviceLocation)).called(1);
      expect(
        container.read(matchmakingPageControllerProvider).phase,
        MatchmakingPhase.searching,
      );
    });

    test(
      'permission denied でも現在地取得へ進み startMatchmaking に location を渡す',
      () async {
        final repository = MockMatchmakingSessionRepository();
        final deviceLocationRepository = MockDeviceLocationRepository();
        final preloader = MockAvatarImagePreloader();
        final startController = StreamController<String>();
        addTearDown(startController.close);

        when(
          deviceLocationRepository.checkDeviceLocationPermission(),
        ).thenAnswer(
          (_) async => DeviceLocationPermissionStatus.denied,
        );
        when(deviceLocationRepository.fetchCurrentDeviceLocation()).thenAnswer(
          (_) async => _deviceLocation,
        );
        when(
          repository.startMatchmaking(any),
        ).thenAnswer((_) => startController.stream);
        when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

        final container = _createContainer(
          repository: repository,
          preloader: preloader,
          navigator: _RecordingMatchmakingPageNavigator(),
          deviceLocationRepository: deviceLocationRepository,
        );
        addTearDown(container.dispose);
        final subscription = container.listen(
          matchmakingPageControllerProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);

        await _flushAsyncTasks();

        verify(
          deviceLocationRepository.checkDeviceLocationPermission(),
        ).called(1);
        verify(deviceLocationRepository.fetchCurrentDeviceLocation()).called(1);
        verify(repository.startMatchmaking(_deviceLocation)).called(1);
        expect(
          container.read(matchmakingPageControllerProvider).phase,
          MatchmakingPhase.searching,
        );
      },
    );

    test('partyId 受信後に getMatchedParty を同じ partyId で1回だけ呼ぶ', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(
        repository.getMatchedParty(partyId: 'party-1'),
      ).thenAnswer((_) async => _matchedPartyWithImages);
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      startController
        ..add('party-1')
        ..add('party-1');
      await _flushAsyncTasks();

      verify(repository.getMatchedParty(partyId: 'party-1')).called(1);
    });

    test('participants 取得後に preloader 完了を待って matched へ進む', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final startController = StreamController<String>();
      final preloadCompleter = Completer<void>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(
        repository.getMatchedParty(partyId: 'party-1'),
      ).thenAnswer((_) async => _matchedPartyWithImages);
      when(preloader.preloadNetworkImages(any)).thenAnswer(
        (_) => preloadCompleter.future,
      );

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      startController.add('party-1');
      await _flushAsyncTasks();

      expect(
        container.read(matchmakingPageControllerProvider).phase,
        MatchmakingPhase.resolvingMatch,
      );
      final capturedUrls =
          verify(
                preloader.preloadNetworkImages(captureAny),
              ).captured.single
              as List<String>;
      expect(
        capturedUrls,
        [
          'https://example.com/avatars/user-1.png',
          'https://example.com/avatars/user-2.png',
        ],
      );

      preloadCompleter.complete();
      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.matched);
      expect(state.partyId, 'party-1');
      expect(state.participants, _matchedPartyWithImages.participants);
    });

    test('cancel で購読停止後に cancelMatchmaking を実行しホームへ戻る', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final events = <String>[];
      final startController = StreamController<String>(
        onCancel: () {
          events.add('subscription');
        },
      );
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(repository.cancelMatchmaking()).thenAnswer((_) async {
        events.add('cancel');
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final navigator = _RecordingMatchmakingPageNavigator(events: events);
      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: navigator,
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      await container
          .read(matchmakingPageControllerProvider.notifier)
          .cancelMatchmaking();

      expect(events, ['subscription', 'cancel', 'home']);
      expect(
        container.read(matchmakingPageControllerProvider).isCancelling,
        isFalse,
      );
    });

    test('cancel 成功時にホーム側の waiting 状態を none へ同期してから戻る', () async {
      final repository = MockMatchmakingSessionRepository();
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final preloader = MockAvatarImagePreloader();
      final events = <String>[];
      final startController = StreamController<String>(
        onCancel: () {
          events.add('subscription');
        },
      );
      final activityStatusController = StreamController<UserActivityStatus>();
      addTearDown(startController.close);
      addTearDown(activityStatusController.close);

      when(
        userActivityStatusRepository.watchMyActivityStatus(),
      ).thenAnswer((_) => activityStatusController.stream);
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));
      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(repository.cancelMatchmaking()).thenAnswer((_) async {
        events.add('cancel');
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final navigator = _RecordingMatchmakingPageNavigator(events: events);
      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: navigator,
        overrides: [
          userActivityStatusRepositoryProvider.overrideWithValue(
            userActivityStatusRepository,
          ),
          overallMatchingStatusRepositoryProvider.overrideWithValue(
            overallMatchingStatusRepository,
          ),
        ],
      );
      addTearDown(container.dispose);
      final homeSubscription = container.listen(
        homePageControllerProvider,
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(homeSubscription.close);
      unawaited(container.read(homePageControllerProvider.notifier).load());
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.waiting),
      );
      await _flushAsyncTasks();
      expect(
        container
            .read(homePageControllerProvider)
            .requireValue
            .shouldRedirectToMatchmaking,
        isTrue,
      );

      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      await container
          .read(matchmakingPageControllerProvider.notifier)
          .cancelMatchmaking();

      final homeState = container.read(homePageControllerProvider).requireValue;
      expect(events, ['subscription', 'cancel', 'home']);
      expect(homeState.matchmakingStatus, MatchmakingStatus.none);
      expect(homeState.shouldRedirectToMatchmaking, isFalse);
    });
  });

  group('異常系', () {
    test(
      'permission が deniedForever の場合は startMatchmaking と cancel を呼ばない',
      () async {
        final repository = MockMatchmakingSessionRepository();
        final deviceLocationRepository = MockDeviceLocationRepository();
        final preloader = MockAvatarImagePreloader();

        when(
          deviceLocationRepository.checkDeviceLocationPermission(),
        ).thenAnswer(
          (_) async => DeviceLocationPermissionStatus.deniedForever,
        );
        when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

        final container = _createContainer(
          repository: repository,
          preloader: preloader,
          navigator: _RecordingMatchmakingPageNavigator(),
          deviceLocationRepository: deviceLocationRepository,
        );
        addTearDown(container.dispose);
        final subscription = container.listen(
          matchmakingPageControllerProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);

        await _flushAsyncTasks();

        final state = container.read(matchmakingPageControllerProvider);
        expect(state.phase, MatchmakingPhase.locationRequired);
        expect(state.error, isA<PermissionException>());
        verify(
          deviceLocationRepository.checkDeviceLocationPermission(),
        ).called(1);
        verifyNever(deviceLocationRepository.fetchCurrentDeviceLocation());
        verifyNever(repository.startMatchmaking(any));
        verifyNever(repository.cancelMatchmaking());
      },
    );

    test(
      '現在地取得失敗時は startMatchmaking と cancel を呼ばず locationFailure になる',
      () async {
        final repository = MockMatchmakingSessionRepository();
        final deviceLocationRepository = MockDeviceLocationRepository();
        final preloader = MockAvatarImagePreloader();
        const locationError = DeviceLocationException(
          reason: DeviceLocationFailureReason.serviceDisabled,
          message: 'device location service disabled',
        );

        when(
          deviceLocationRepository.checkDeviceLocationPermission(),
        ).thenAnswer(
          (_) async => DeviceLocationPermissionStatus.whileInUse,
        );
        when(
          deviceLocationRepository.fetchCurrentDeviceLocation(),
        ).thenThrow(locationError);
        when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

        final container = _createContainer(
          repository: repository,
          preloader: preloader,
          navigator: _RecordingMatchmakingPageNavigator(),
          deviceLocationRepository: deviceLocationRepository,
        );
        addTearDown(container.dispose);
        final subscription = container.listen(
          matchmakingPageControllerProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);

        await _flushAsyncTasks();

        final state = container.read(matchmakingPageControllerProvider);
        expect(state.phase, MatchmakingPhase.locationFailure);
        expect(state.error, same(locationError));
        verify(
          deviceLocationRepository.checkDeviceLocationPermission(),
        ).called(1);
        verify(deviceLocationRepository.fetchCurrentDeviceLocation()).called(1);
        verifyNever(repository.startMatchmaking(any));
        verifyNever(repository.cancelMatchmaking());
      },
    );

    test(
      'home の waiting 自動遷移後に locationRequired から戻る時は cancel して同期する',
      () async {
        final repository = MockMatchmakingSessionRepository();
        final deviceLocationRepository = MockDeviceLocationRepository();
        final userActivityStatusRepository = MockUserActivityStatusRepository();
        final overallMatchingStatusRepository =
            MockOverallMatchingStatusRepository();
        final preloader = MockAvatarImagePreloader();
        final events = <String>[];
        final activityStatusController = StreamController<UserActivityStatus>();
        addTearDown(activityStatusController.close);

        when(
          deviceLocationRepository.checkDeviceLocationPermission(),
        ).thenAnswer(
          (_) async => DeviceLocationPermissionStatus.deniedForever,
        );
        when(
          userActivityStatusRepository.watchMyActivityStatus(),
        ).thenAnswer((_) => activityStatusController.stream);
        when(
          overallMatchingStatusRepository.watchOverallMatchingStatus(),
        ).thenAnswer((_) => Stream.value(_overallStatus));
        when(repository.cancelMatchmaking()).thenAnswer((_) async {
          events.add('cancel');
        });
        when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

        final navigator = _RecordingMatchmakingPageNavigator(events: events);
        final container = _createContainer(
          repository: repository,
          preloader: preloader,
          navigator: navigator,
          deviceLocationRepository: deviceLocationRepository,
          overrides: [
            userActivityStatusRepositoryProvider.overrideWithValue(
              userActivityStatusRepository,
            ),
            overallMatchingStatusRepositoryProvider.overrideWithValue(
              overallMatchingStatusRepository,
            ),
          ],
        );
        addTearDown(container.dispose);
        final homeSubscription = container.listen(
          homePageControllerProvider,
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(homeSubscription.close);
        unawaited(container.read(homePageControllerProvider.notifier).load());
        activityStatusController.add(
          const UserActivityStatus(
            matchmakingStatus: MatchmakingStatus.waiting,
          ),
        );
        await _flushAsyncTasks();
        expect(
          container
              .read(homePageControllerProvider)
              .requireValue
              .shouldRedirectToMatchmaking,
          isTrue,
        );

        final subscription = container.listen(
          matchmakingPageControllerProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);
        await _flushAsyncTasks();

        expect(
          container.read(matchmakingPageControllerProvider).phase,
          MatchmakingPhase.locationRequired,
        );
        verifyNever(repository.startMatchmaking(any));

        await container
            .read(matchmakingPageControllerProvider.notifier)
            .goHome();

        final homeState = container
            .read(homePageControllerProvider)
            .requireValue;
        expect(events, ['cancel', 'home']);
        expect(homeState.matchmakingStatus, MatchmakingStatus.none);
        expect(homeState.shouldRedirectToMatchmaking, isFalse);
        verify(repository.cancelMatchmaking()).called(1);
      },
    );

    test('startMatchmaking stream が通常の NetworkException で切れたら再接続する', () async {
      final repository = MockMatchmakingSessionRepository();
      final deviceLocationRepository = MockDeviceLocationRepository();
      final preloader = MockAvatarImagePreloader();
      final firstStartController = StreamController<String>();
      final secondStartController = StreamController<String>();
      addTearDown(firstStartController.close);
      addTearDown(secondStartController.close);

      when(deviceLocationRepository.checkDeviceLocationPermission()).thenAnswer(
        (_) async => DeviceLocationPermissionStatus.whileInUse,
      );
      when(deviceLocationRepository.fetchCurrentDeviceLocation()).thenAnswer(
        (_) async => _deviceLocation,
      );
      var startMatchmakingCallCount = 0;
      when(repository.startMatchmaking(any)).thenAnswer((_) {
        startMatchmakingCallCount += 1;
        return switch (startMatchmakingCallCount) {
          1 => firstStartController.stream,
          _ => secondStartController.stream,
        };
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
        deviceLocationRepository: deviceLocationRepository,
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      firstStartController.addError(
        const NetworkException(message: 'stream disconnected'),
      );
      await _flushAsyncTasks();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.searching);
      expect(state.error, isNull);
      verify(repository.startMatchmaking(any)).called(2);
      verify(deviceLocationRepository.fetchCurrentDeviceLocation()).called(2);
    });

    test('startMatchmaking stream がタイムアウトしたら error になる', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      startController.addError(const NetworkException(message: 'HTTP 504'));
      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.error);
      expect(state.error, isA<NetworkException>());
      verify(repository.startMatchmaking(any)).called(1);
    });

    test('partyId未解決のerrorからホームへ戻る時にcancelMatchmakingを実行する', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final events = <String>[];
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(repository.cancelMatchmaking()).thenAnswer((_) async {
        events.add('cancel');
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final navigator = _RecordingMatchmakingPageNavigator(events: events);
      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: navigator,
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      startController.addError(const NetworkException(message: 'HTTP 504'));
      await _flushAsyncTasks();

      await container.read(matchmakingPageControllerProvider.notifier).goHome();

      expect(events, ['cancel', 'home']);
      expect(navigator.homeCalls, 1);
      verify(repository.cancelMatchmaking()).called(1);
    });

    test('errorからホームへ戻る時のcancel失敗ではホームへ戻らない', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final navigator = _RecordingMatchmakingPageNavigator();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(repository.cancelMatchmaking()).thenAnswer((_) async {
        throw const FormatException('cancel failed');
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: navigator,
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      startController.addError(const NetworkException(message: 'HTTP 504'));
      await _flushAsyncTasks();

      await container.read(matchmakingPageControllerProvider.notifier).goHome();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.error);
      expect(state.isCancelling, isFalse);
      expect(state.error, isA<FormatException>());
      expect(navigator.homeCalls, 0);
    });

    test('partyId解決後のerrorからホームへ戻る時はcancelMatchmakingを実行しない', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final navigator = _RecordingMatchmakingPageNavigator();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(
        repository.getMatchedParty(partyId: 'party-1'),
      ).thenAnswer((_) async {
        throw const FormatException('get matched failed');
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: navigator,
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      startController.add('party-1');
      await _flushAsyncTasks();

      await container.read(matchmakingPageControllerProvider.notifier).goHome();

      expect(navigator.homeCalls, 1);
      verifyNever(repository.cancelMatchmaking());
    });

    test('startMatchmaking stream が完了したら再接続する', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final firstStartController = StreamController<String>();
      final secondStartController = StreamController<String>();
      addTearDown(firstStartController.close);
      addTearDown(secondStartController.close);

      var startMatchmakingCallCount = 0;
      when(repository.startMatchmaking(any)).thenAnswer((_) {
        startMatchmakingCallCount += 1;
        return switch (startMatchmakingCallCount) {
          1 => firstStartController.stream,
          _ => secondStartController.stream,
        };
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      await firstStartController.close();
      await _flushAsyncTasks();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.searching);
      expect(state.error, isNull);
      verify(repository.startMatchmaking(any)).called(2);
    });

    test(
      'startMatchmaking stream が NetworkException 以外で失敗したら error になる',
      () async {
        final repository = MockMatchmakingSessionRepository();
        final preloader = MockAvatarImagePreloader();
        final startController = StreamController<String>();
        addTearDown(startController.close);

        when(
          repository.startMatchmaking(any),
        ).thenAnswer((_) => startController.stream);
        when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

        final container = _createContainer(
          repository: repository,
          preloader: preloader,
          navigator: _RecordingMatchmakingPageNavigator(),
        );
        addTearDown(container.dispose);
        final subscription = container.listen(
          matchmakingPageControllerProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);
        await _flushAsyncTasks();

        startController.addError(const FormatException('stream failed'));
        await _flushAsyncTasks();

        final state = container.read(matchmakingPageControllerProvider);
        expect(state.phase, MatchmakingPhase.error);
        expect(state.error, isA<FormatException>());
      },
    );

    test('startMatchmaking 失敗時に error になる', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();

      when(
        repository.startMatchmaking(any),
      ).thenThrow(const FormatException('start failed'));
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.error);
      expect(state.error, isA<FormatException>());
    });

    test('getMatchedParty 失敗時に error になる', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(
        repository.getMatchedParty(partyId: 'party-1'),
      ).thenAnswer((_) async {
        throw const FormatException('get matched failed');
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      startController.add('party-1');
      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.error);
      expect(state.error, isA<FormatException>());
    });

    test('cancel 失敗時に error になる', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final navigator = _RecordingMatchmakingPageNavigator();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(repository.cancelMatchmaking()).thenAnswer((_) async {
        throw const FormatException('cancel failed');
      });
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {});

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: navigator,
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      await container
          .read(matchmakingPageControllerProvider.notifier)
          .cancelMatchmaking();
      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.error);
      expect(state.error, isA<FormatException>());
      expect(navigator.homeCalls, 0);
    });

    test('preloader 失敗時も matched へ進む', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(any),
      ).thenAnswer((_) => startController.stream);
      when(
        repository.getMatchedParty(partyId: 'party-1'),
      ).thenAnswer((_) async => _matchedPartyWithImages);
      when(preloader.preloadNetworkImages(any)).thenAnswer((_) async {
        throw const FormatException('preload failed');
      });

      final container = _createContainer(
        repository: repository,
        preloader: preloader,
        navigator: _RecordingMatchmakingPageNavigator(),
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        matchmakingPageControllerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await _flushAsyncTasks();

      startController.add('party-1');
      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.matched);
      expect(state.error, isNull);
      expect(state.partyId, 'party-1');
      expect(state.participants, _matchedPartyWithImages.participants);
    });
  });
}

ProviderContainer _createContainer({
  required MatchmakingSessionRepository repository,
  required AvatarImagePreloader preloader,
  required MatchmakingPageNavigator navigator,
  DeviceLocationRepository? deviceLocationRepository,
  List<Override> overrides = const [],
}) {
  final resolvedDeviceLocationRepository =
      deviceLocationRepository ?? _createDefaultDeviceLocationRepository();

  return ProviderContainer(
    overrides: [
      matchmakingSessionRepositoryProvider.overrideWithValue(repository),
      deviceLocationRepositoryProvider.overrideWithValue(
        resolvedDeviceLocationRepository,
      ),
      avatarImagePreloaderProvider.overrideWithValue(preloader),
      matchmakingPageNavigatorProvider.overrideWithValue(navigator),
      currentUserIdProvider.overrideWithValue('user-1'),
      currentUserAvatarUrlProvider.overrideWithValue(
        'https://example.com/avatars/current-user.png',
      ),
      ...overrides,
    ],
  );
}

MockDeviceLocationRepository _createDefaultDeviceLocationRepository() {
  final repository = MockDeviceLocationRepository();
  when(repository.checkDeviceLocationPermission()).thenAnswer(
    (_) async => DeviceLocationPermissionStatus.whileInUse,
  );
  when(
    repository.fetchCurrentDeviceLocation(),
  ).thenAnswer((_) async => _deviceLocation);
  return repository;
}

Future<void> _flushAsyncTasks() async {
  await pumpEventQueue(times: 20);
}

final class _RecordingMatchmakingPageNavigator
    implements MatchmakingPageNavigator {
  _RecordingMatchmakingPageNavigator({List<String>? events})
    : _events = events ?? <String>[];

  final List<String> _events;
  int homeCalls = 0;
  String? openedPartyId;

  @override
  void goHome() {
    homeCalls += 1;
    _events.add('home');
  }

  @override
  void openGroupChat({required String partyId}) {
    openedPartyId = partyId;
    _events.add('chat:$partyId');
  }
}

const _matchedPartyWithImages = MatchedParty(
  partyId: 'party-1',
  participants: [
    MatchedPartyParticipant(
      userId: 'user-1',
      name: 'Taro',
      avatarImageUrl: 'https://example.com/avatars/user-1.png',
    ),
    MatchedPartyParticipant(
      userId: 'user-2',
      name: 'Hanako',
      avatarImageUrl: 'https://example.com/avatars/user-2.png',
    ),
    MatchedPartyParticipant(userId: 'user-3', name: 'Jiro'),
    MatchedPartyParticipant(userId: 'user-4', name: 'Saburo'),
  ],
);

const _deviceLocation = DeviceLocation(
  latitude: 35.681236,
  longitude: 139.767125,
);

final _overallStatus = OverallMatchingStatus(
  waitingUserCount: 248,
  lastUpdatedAt: DateTime(2026, 4, 23, 12, 34),
);
