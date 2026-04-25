import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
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
        repository.startMatchmaking(),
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

      verify(repository.startMatchmaking()).called(1);
      expect(
        container.read(matchmakingPageControllerProvider).phase,
        MatchmakingPhase.searching,
      );
    });

    test('partyId 受信後に getMatchedParty を同じ partyId で1回だけ呼ぶ', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final startController = StreamController<String>();
      addTearDown(startController.close);

      when(
        repository.startMatchmaking(),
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
        repository.startMatchmaking(),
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
        repository.startMatchmaking(),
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
  });

  group('異常系', () {
    test('startMatchmaking stream が NetworkException で切れたら再接続する', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final firstStartController = StreamController<String>();
      final secondStartController = StreamController<String>();
      addTearDown(firstStartController.close);
      addTearDown(secondStartController.close);

      var startMatchmakingCallCount = 0;
      when(repository.startMatchmaking()).thenAnswer((_) {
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

      firstStartController.addError(
        const NetworkException(message: 'stream disconnected'),
      );
      await _flushAsyncTasks();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await _flushAsyncTasks();

      final state = container.read(matchmakingPageControllerProvider);
      expect(state.phase, MatchmakingPhase.searching);
      expect(state.error, isNull);
      verify(repository.startMatchmaking()).called(2);
    });

    test('startMatchmaking stream が完了したら再接続する', () async {
      final repository = MockMatchmakingSessionRepository();
      final preloader = MockAvatarImagePreloader();
      final firstStartController = StreamController<String>();
      final secondStartController = StreamController<String>();
      addTearDown(firstStartController.close);
      addTearDown(secondStartController.close);

      var startMatchmakingCallCount = 0;
      when(repository.startMatchmaking()).thenAnswer((_) {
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
      verify(repository.startMatchmaking()).called(2);
    });

    test(
      'startMatchmaking stream が NetworkException 以外で失敗したら error になる',
      () async {
        final repository = MockMatchmakingSessionRepository();
        final preloader = MockAvatarImagePreloader();
        final startController = StreamController<String>();
        addTearDown(startController.close);

        when(
          repository.startMatchmaking(),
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
        repository.startMatchmaking(),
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
        repository.startMatchmaking(),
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
        repository.startMatchmaking(),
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
        repository.startMatchmaking(),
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
}) {
  return ProviderContainer(
    overrides: [
      matchmakingSessionRepositoryProvider.overrideWithValue(repository),
      avatarImagePreloaderProvider.overrideWithValue(preloader),
      matchmakingPageNavigatorProvider.overrideWithValue(navigator),
      currentUserIdProvider.overrideWithValue('user-1'),
      currentUserAvatarUrlProvider.overrideWithValue(
        'https://example.com/avatars/current-user.png',
      ),
    ],
  );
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
