// ignore_for_file: close_sinks

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/home_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/home_page_state.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([
  MockSpec<UserActivityStatusRepository>(),
  MockSpec<OverallMatchingStatusRepository>(),
])
import 'home_page_controller_test.mocks.dart';

void main() {
  group('HomePageController', () {
    late MockUserActivityStatusRepository userActivityStatusRepository;
    late MockOverallMatchingStatusRepository overallMatchingStatusRepository;
    late ProviderContainer container;

    setUp(() {
      userActivityStatusRepository = MockUserActivityStatusRepository();
      overallMatchingStatusRepository = MockOverallMatchingStatusRepository();
      container = ProviderContainer(
        overrides: [
          userActivityStatusRepositoryProvider.overrideWithValue(
            userActivityStatusRepository,
          ),
          overallMatchingStatusRepositoryProvider.overrideWithValue(
            overallMatchingStatusRepository,
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    group('正常系', () {
      test('初回ロード時に本人状態と待機人数の初回値を合流する', () async {
        final activityStatusController = _stubActivityStatusStream(
          userActivityStatusRepository,
        );
        final overallStatusController = _stubOverallStatusStream(
          overallMatchingStatusRepository,
        );
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        activityStatusController.add(_noneActivityStatus);
        overallStatusController.add(_initialOverallStatus);
        await _waitForHomeState(container, (state) => state.hasValue);

        final state = container.read(homePageControllerProvider).requireValue;

        verify(userActivityStatusRepository.watchMyActivityStatus()).called(1);
        verify(
          overallMatchingStatusRepository.watchOverallMatchingStatus(),
        ).called(1);
        verifyNever(userActivityStatusRepository.getMyActivityStatus());
        expect(state.activityStatus.matchmakingStatus, MatchmakingStatus.none);
        expect(state.overallStatus, _initialOverallStatus);
        expect(state.isActivityStatusReconnecting, isFalse);
        expect(state.isWaitingCountReconnecting, isFalse);
      });

      test('activity stream の後続イベントで本人状態を更新する', () async {
        final activityStatusController = _stubActivityStatusStream(
          userActivityStatusRepository,
        );
        final overallStatusController = _stubOverallStatusStream(
          overallMatchingStatusRepository,
        );
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        activityStatusController.add(_noneActivityStatus);
        overallStatusController.add(_initialOverallStatus);
        await _waitForHomeState(container, (state) => state.hasValue);

        activityStatusController.add(_waitingActivityStatus);
        await _waitForHomeState(
          container,
          (state) =>
              state.asData?.value.activityStatus == _waitingActivityStatus,
        );

        final currentState = container.read(homePageControllerProvider);
        expect(
          currentState.asData?.value.activityStatus,
          _waitingActivityStatus,
        );
        expect(currentState.asData?.value.overallStatus, _initialOverallStatus);
      });

      test('待機人数 stream の後続イベントで待機人数表示を更新する', () async {
        final activityStatusController = _stubActivityStatusStream(
          userActivityStatusRepository,
        );
        final overallStatusController = _stubOverallStatusStream(
          overallMatchingStatusRepository,
        );
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        activityStatusController.add(_noneActivityStatus);
        overallStatusController.add(_initialOverallStatus);
        await _waitForHomeState(container, (state) => state.hasValue);

        overallStatusController.add(_updatedOverallStatus);
        await _waitForHomeState(
          container,
          (state) => state.asData?.value.overallStatus == _updatedOverallStatus,
        );

        final currentState = container.read(homePageControllerProvider);
        expect(currentState.asData?.value.activityStatus, _noneActivityStatus);
        expect(currentState.asData?.value.overallStatus, _updatedOverallStatus);
      });

      test('キャンセル同期で waiting 状態を none へ更新する', () async {
        final activityStatusController = _stubActivityStatusStream(
          userActivityStatusRepository,
        );
        final overallStatusController = _stubOverallStatusStream(
          overallMatchingStatusRepository,
        );
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        activityStatusController.add(_waitingActivityStatus);
        overallStatusController.add(_initialOverallStatus);
        await _waitForHomeState(container, (state) => state.hasValue);

        expect(
          container
              .read(homePageControllerProvider)
              .requireValue
              .shouldRedirectToMatchmaking,
          isTrue,
        );

        container
            .read(homePageControllerProvider.notifier)
            .markMatchmakingCancelled();

        final state = container.read(homePageControllerProvider).requireValue;
        expect(state.matchmakingStatus, MatchmakingStatus.none);
        expect(state.shouldRedirectToMatchmaking, isFalse);
        expect(state.overallStatus, _initialOverallStatus);
      });

      test('activity stream が途切れても自動再接続後に更新を再開する', () async {
        final firstActivityController = StreamController<UserActivityStatus>();
        final secondActivityController = StreamController<UserActivityStatus>();
        final overallStatusController = _stubOverallStatusStream(
          overallMatchingStatusRepository,
        );
        var watchCount = 0;
        when(userActivityStatusRepository.watchMyActivityStatus()).thenAnswer((
          _,
        ) {
          watchCount += 1;
          return watchCount == 1
              ? firstActivityController.stream
              : secondActivityController.stream;
        });
        addTearDown(firstActivityController.close);
        addTearDown(secondActivityController.close);
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        firstActivityController.add(_noneActivityStatus);
        overallStatusController.add(_initialOverallStatus);
        await _waitForHomeState(container, (state) => state.hasValue);

        firstActivityController.addError(
          const FormatException('stream failed'),
        );
        await _waitForHomeState(
          container,
          (state) => state.asData?.value.isActivityStatusReconnecting ?? false,
        );

        final reconnectingState = container.read(homePageControllerProvider);
        expect(
          reconnectingState.asData?.value.isActivityStatusReconnecting,
          isTrue,
        );
        expect(
          reconnectingState.asData?.value.activityStatus,
          _noneActivityStatus,
        );

        await Future<void>.delayed(
          const Duration(seconds: 1, milliseconds: 50),
        );
        secondActivityController.add(_waitingActivityStatus);
        await _waitForHomeState(
          container,
          (state) =>
              state.asData?.value.activityStatus == _waitingActivityStatus,
        );

        final currentState = container.read(homePageControllerProvider);
        expect(
          currentState.asData?.value.activityStatus,
          _waitingActivityStatus,
        );
        expect(
          currentState.asData?.value.isActivityStatusReconnecting,
          isFalse,
        );
        verify(userActivityStatusRepository.watchMyActivityStatus()).called(2);
      });

      test('activity stream 再接続の cancel 待ち中に retry しても購読を重複しない', () async {
        final firstCancelStarted = Completer<void>();
        final firstCancelCompleter = Completer<void>();
        final firstActivityController = StreamController<UserActivityStatus>(
          onCancel: () {
            if (!firstCancelStarted.isCompleted) {
              firstCancelStarted.complete();
            }
            return firstCancelCompleter.future;
          },
        );
        final secondActivityController = StreamController<UserActivityStatus>();
        final firstOverallController =
            StreamController<OverallMatchingStatus>();
        final secondOverallController =
            StreamController<OverallMatchingStatus>();
        var activityWatchCount = 0;
        when(userActivityStatusRepository.watchMyActivityStatus()).thenAnswer((
          _,
        ) {
          activityWatchCount += 1;
          return switch (activityWatchCount) {
            1 => firstActivityController.stream,
            2 => secondActivityController.stream,
            _ => const Stream<UserActivityStatus>.empty(),
          };
        });
        var overallWatchCount = 0;
        when(
          overallMatchingStatusRepository.watchOverallMatchingStatus(),
        ).thenAnswer((_) {
          overallWatchCount += 1;
          return overallWatchCount == 1
              ? firstOverallController.stream
              : secondOverallController.stream;
        });
        addTearDown(() async {
          if (!firstCancelCompleter.isCompleted) {
            firstCancelCompleter.complete();
          }
          await firstActivityController.close();
          await secondActivityController.close();
          await firstOverallController.close();
          await secondOverallController.close();
        });
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        firstActivityController.add(_noneActivityStatus);
        firstOverallController.add(_initialOverallStatus);
        await _waitForHomeState(container, (state) => state.hasValue);

        firstActivityController.addError(
          const FormatException('stream failed'),
        );
        await _waitForHomeState(
          container,
          (state) => state.asData?.value.isActivityStatusReconnecting ?? false,
        );
        await Future<void>.delayed(
          const Duration(seconds: 1, milliseconds: 50),
        );
        await firstCancelStarted.future.timeout(const Duration(seconds: 1));

        final retryFuture = container
            .read(homePageControllerProvider.notifier)
            .retry();
        firstCancelCompleter.complete();
        await _waitForHomeState(container, (_) => overallWatchCount == 2);

        expect(activityWatchCount, 2);

        secondActivityController.add(_waitingActivityStatus);
        secondOverallController.add(_updatedOverallStatus);
        await retryFuture;

        final currentState = container.read(homePageControllerProvider);
        expect(
          currentState.asData?.value.activityStatus,
          _waitingActivityStatus,
        );
        expect(currentState.asData?.value.overallStatus, _updatedOverallStatus);
      });

      test('待機人数 stream が途切れても自動再接続後に更新を再開する', () async {
        final activityStatusController = _stubActivityStatusStream(
          userActivityStatusRepository,
        );
        final firstController = StreamController<OverallMatchingStatus>();
        final secondController = StreamController<OverallMatchingStatus>();
        var watchCount = 0;
        when(
          overallMatchingStatusRepository.watchOverallMatchingStatus(),
        ).thenAnswer((_) {
          watchCount += 1;
          return watchCount == 1
              ? firstController.stream
              : secondController.stream;
        });
        addTearDown(firstController.close);
        addTearDown(secondController.close);
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        activityStatusController.add(_noneActivityStatus);
        firstController.add(_initialOverallStatus);
        await _waitForHomeState(container, (state) => state.hasValue);

        firstController.addError(const FormatException('stream failed'));
        await _waitForHomeState(
          container,
          (state) => state.asData?.value.isWaitingCountReconnecting ?? false,
        );

        final reconnectingState = container.read(homePageControllerProvider);
        expect(
          reconnectingState.asData?.value.isWaitingCountReconnecting,
          isTrue,
        );

        await Future<void>.delayed(
          const Duration(seconds: 1, milliseconds: 50),
        );
        secondController.add(_reconnectedOverallStatus);
        await _waitForHomeState(
          container,
          (state) =>
              state.asData?.value.overallStatus == _reconnectedOverallStatus,
        );

        final currentState = container.read(homePageControllerProvider);
        expect(
          currentState.asData?.value.overallStatus,
          _reconnectedOverallStatus,
        );
        expect(currentState.asData?.value.isWaitingCountReconnecting, isFalse);
        verify(
          overallMatchingStatusRepository.watchOverallMatchingStatus(),
        ).called(2);
      });

      test('待機人数 stream が完了しても自動再接続後に更新を再開する', () async {
        final activityStatusController = _stubActivityStatusStream(
          userActivityStatusRepository,
        );
        final firstController = StreamController<OverallMatchingStatus>();
        final secondController = StreamController<OverallMatchingStatus>();
        var watchCount = 0;
        when(
          overallMatchingStatusRepository.watchOverallMatchingStatus(),
        ).thenAnswer((_) {
          watchCount += 1;
          return watchCount == 1
              ? firstController.stream
              : secondController.stream;
        });
        addTearDown(firstController.close);
        addTearDown(secondController.close);
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        activityStatusController.add(_noneActivityStatus);
        firstController.add(_initialOverallStatus);
        await _waitForHomeState(container, (state) => state.hasValue);

        await firstController.close();
        await _waitForHomeState(
          container,
          (state) => state.asData?.value.isWaitingCountReconnecting ?? false,
        );

        await Future<void>.delayed(
          const Duration(seconds: 1, milliseconds: 50),
        );
        secondController.add(_reconnectedOverallStatus);
        await _waitForHomeState(
          container,
          (state) =>
              state.asData?.value.overallStatus == _reconnectedOverallStatus,
        );

        final currentState = container.read(homePageControllerProvider);
        expect(
          currentState.asData?.value.overallStatus,
          _reconnectedOverallStatus,
        );
        expect(currentState.asData?.value.isWaitingCountReconnecting, isFalse);
        verify(
          overallMatchingStatusRepository.watchOverallMatchingStatus(),
        ).called(2);
      });
    });

    group('異常系', () {
      test('activity stream が初回値なしで失敗したら error になる', () async {
        _stubOverallStatusStream(overallMatchingStatusRepository);
        when(userActivityStatusRepository.watchMyActivityStatus()).thenAnswer(
          (_) => Stream<UserActivityStatus>.error(
            const NetworkException(message: 'request failed'),
          ),
        );
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        await _waitForHomeState(container, (state) => state.hasError);

        final currentState = container.read(homePageControllerProvider);
        expect(currentState.hasError, isTrue);
        expect(currentState.error, isA<NetworkException>());
      });

      test('待機人数 stream が初回値なしで完了したら error になる', () async {
        final activityStatusController = _stubActivityStatusStream(
          userActivityStatusRepository,
        );
        final overallStatusController = _stubOverallStatusStream(
          overallMatchingStatusRepository,
        );
        final subscription = _keepAliveController(container);
        addTearDown(subscription.close);

        unawaited(container.read(homePageControllerProvider.notifier).load());
        activityStatusController.add(_noneActivityStatus);
        await overallStatusController.close();
        await _waitForHomeState(container, (state) => state.hasError);

        final currentState = container.read(homePageControllerProvider);
        expect(currentState.hasError, isTrue);
        expect(currentState.error, isA<NetworkException>());
      });
    });
  });
}

const _noneActivityStatus = UserActivityStatus(
  matchmakingStatus: MatchmakingStatus.none,
);

const _waitingActivityStatus = UserActivityStatus(
  matchmakingStatus: MatchmakingStatus.waiting,
);

final _initialOverallStatus = OverallMatchingStatus(
  waitingUserCount: 248,
  lastUpdatedAt: DateTime(2026, 4, 23, 12, 34),
);

final _updatedOverallStatus = OverallMatchingStatus(
  waitingUserCount: 312,
  lastUpdatedAt: DateTime(2026, 4, 23, 12, 40),
);

final _reconnectedOverallStatus = OverallMatchingStatus(
  waitingUserCount: 420,
  lastUpdatedAt: DateTime(2026, 4, 23, 12, 48),
);

StreamController<UserActivityStatus> _stubActivityStatusStream(
  MockUserActivityStatusRepository repository,
) {
  final controller = StreamController<UserActivityStatus>();
  when(repository.watchMyActivityStatus()).thenAnswer((_) => controller.stream);
  addTearDown(controller.close);
  return controller;
}

StreamController<OverallMatchingStatus> _stubOverallStatusStream(
  MockOverallMatchingStatusRepository repository,
) {
  final controller = StreamController<OverallMatchingStatus>();
  when(repository.watchOverallMatchingStatus()).thenAnswer(
    (_) => controller.stream,
  );
  addTearDown(controller.close);
  return controller;
}

ProviderSubscription<AsyncValue<HomePageState>> _keepAliveController(
  ProviderContainer container,
) {
  return container.listen(
    homePageControllerProvider,
    (_, _) {},
    fireImmediately: true,
  );
}

Future<void> _waitForHomeState(
  ProviderContainer container,
  bool Function(AsyncValue<HomePageState> state) matcher,
) async {
  for (var i = 0; i < 150; i++) {
    final currentState = container.read(homePageControllerProvider);
    if (matcher(currentState)) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  fail('Timed out waiting for home page controller state.');
}
