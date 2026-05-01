import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/history/state/history_page_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_state.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<HistoryRepository>()])
import 'history_page_controller_test.mocks.dart';

void main() {
  late DebugPrintCallback originalDebugPrint;
  late List<String> debugLogs;

  setUp(() {
    originalDebugPrint = debugPrint;
    debugLogs = <String>[];
    debugPrint = (message, {wrapWidth}) {
      if (message != null) {
        debugLogs.add(message);
      }
    };
  });

  tearDown(() {
    debugPrint = originalDebugPrint;
  });

  group('正常系', () {
    test('初回build時に履歴一覧を取得する', () async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) async => _firstHistories,
      );
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final state = await container.read(historyPageControllerProvider.future);

      expect(state, _firstHistories);
      verify(repository.listHistorySummaries()).called(1);
    });

    test('refreshで履歴一覧を再取得する', () async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        return callCount == 1 ? _firstHistories : _secondHistories;
      });
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(historyPageControllerProvider.future);
      await container.read(historyPageControllerProvider.notifier).refresh();

      final currentState = container.read(historyPageControllerProvider);
      expect(currentState.asData?.value, _secondHistories);
      verify(repository.listHistorySummaries()).called(2);
    });

    test('refresh中に再度refreshしても再取得は1回だけ実行する', () async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      final refreshCompleter = Completer<List<HistorySummary>>();
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        if (callCount == 1) {
          return _firstHistories;
        }

        return refreshCompleter.future;
      });
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await container.read(historyPageControllerProvider.future);

      final notifier = container.read(historyPageControllerProvider.notifier);
      final firstRefresh = notifier.refresh();
      final secondRefresh = notifier.refresh();

      expect(callCount, 2);

      refreshCompleter.complete(_secondHistories);
      await Future.wait([firstRefresh, secondRefresh]);

      final currentState = container.read(historyPageControllerProvider);
      expect(currentState.asData?.value, _secondHistories);
      verify(repository.listHistorySummaries()).called(2);
    });

    test('History表示前に受信済みのlatestMessageを初回取得後に反映する', () async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) async => _firstHistories,
      );
      final chatRepository = FakeChatRepository();
      addTearDown(chatRepository.close);
      final container = ProviderContainer(
        overrides: [
          historyRepositoryProvider.overrideWithValue(repository),
          chatRepositoryProvider.overrideWithValue(chatRepository),
          currentUserIdProvider.overrideWithValue('user-1'),
        ],
      );
      addTearDown(container.dispose);
      final messageEventsSubscription = _keepAliveMessageEvents(container);
      addTearDown(messageEventsSubscription.close);

      chatRepository.addEvent(
        _message(
          messageId: 'message-new',
          partyId: 'party-2',
          content: 'あとから反映されるメッセージ',
          lastUpdatedAt: DateTime.utc(2026, 4, 23, 16),
        ),
      );
      await _waitForMessageEventsState(
        container,
        (state) => state.eventSequence == 1,
      );

      final state = await container.read(historyPageControllerProvider.future);

      expect(state.first.partyId, 'party-2');
      expect(state.first.lastMessage?.content, 'あとから反映されるメッセージ');
      expect(
        state.first.lastMessage?.sentAt,
        DateTime.utc(2026, 4, 23, 16),
      );
      verify(repository.listHistorySummaries()).called(1);
    });

    test('初回load中に届いたeventをload完了後に反映する', () async {
      final repository = MockHistoryRepository();
      final loadCompleter = Completer<List<HistorySummary>>();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) => loadCompleter.future,
      );
      final chatRepository = FakeChatRepository();
      addTearDown(chatRepository.close);
      final container = ProviderContainer(
        overrides: [
          historyRepositoryProvider.overrideWithValue(repository),
          chatRepositoryProvider.overrideWithValue(chatRepository),
          currentUserIdProvider.overrideWithValue('user-1'),
        ],
      );
      addTearDown(container.dispose);
      final subscription = _keepAliveController(container);
      addTearDown(subscription.close);

      final historyFuture = container.read(
        historyPageControllerProvider.future,
      );
      chatRepository.addEvent(
        _message(
          messageId: 'message-new',
          partyId: 'party-2',
          content: 'load中のメッセージ',
          lastUpdatedAt: DateTime.utc(2026, 4, 23, 17),
        ),
      );
      await _waitForMessageEventsState(
        container,
        (state) => state.eventSequence == 1,
      );

      loadCompleter.complete(_firstHistories);
      final state = await historyFuture;

      expect(state.first.partyId, 'party-2');
      expect(state.first.lastMessage?.content, 'load中のメッセージ');
      expect(
        state.first.lastMessage?.sentAt,
        DateTime.utc(2026, 4, 23, 17),
      );
      verify(repository.listHistorySummaries()).called(1);
    });

    test('refresh中に届いたeventをrefresh完了後に反映する', () async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      final refreshCompleter = Completer<List<HistorySummary>>();
      when(repository.listHistorySummaries()).thenAnswer((_) {
        callCount += 1;
        if (callCount == 1) {
          return Future<List<HistorySummary>>.value(_firstHistories);
        }

        return refreshCompleter.future;
      });
      final chatRepository = FakeChatRepository();
      addTearDown(chatRepository.close);
      final container = ProviderContainer(
        overrides: [
          historyRepositoryProvider.overrideWithValue(repository),
          chatRepositoryProvider.overrideWithValue(chatRepository),
          currentUserIdProvider.overrideWithValue('user-1'),
        ],
      );
      addTearDown(container.dispose);
      final subscription = _keepAliveController(container);
      addTearDown(subscription.close);

      await container.read(historyPageControllerProvider.future);
      final refreshFuture = container
          .read(historyPageControllerProvider.notifier)
          .refresh();
      chatRepository.addEvent(
        _message(
          messageId: 'message-new',
          partyId: 'party-2',
          content: 'refresh中のメッセージ',
          lastUpdatedAt: DateTime.utc(2026, 4, 23, 18),
        ),
      );
      await _waitForMessageEventsState(
        container,
        (state) => state.eventSequence == 1,
      );

      refreshCompleter.complete(_firstHistories);
      await refreshFuture;
      await _waitForHistoryState(
        container,
        (state) =>
            state.asData?.value.first.lastMessage?.content == 'refresh中のメッセージ',
      );

      final state = container.read(historyPageControllerProvider).requireValue;
      expect(state.first.partyId, 'party-2');
      expect(state.first.lastMessage?.content, 'refresh中のメッセージ');
      expect(
        state.first.lastMessage?.sentAt,
        DateTime.utc(2026, 4, 23, 18),
      );
      verify(repository.listHistorySummaries()).called(2);
    });

    test('既存partyのeventでlastMessageを更新して先頭へ移動する', () async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenAnswer(
        (_) async => _firstHistories,
      );
      final chatRepository = FakeChatRepository();
      addTearDown(chatRepository.close);
      final container = ProviderContainer(
        overrides: [
          historyRepositoryProvider.overrideWithValue(repository),
          chatRepositoryProvider.overrideWithValue(chatRepository),
          currentUserIdProvider.overrideWithValue('user-1'),
        ],
      );
      addTearDown(container.dispose);
      final subscription = _keepAliveController(container);
      addTearDown(subscription.close);

      await container.read(historyPageControllerProvider.future);

      chatRepository.addEvent(
        _message(
          messageId: 'message-new',
          partyId: 'party-2',
          content: '新しいメッセージ',
          lastUpdatedAt: DateTime.utc(2026, 4, 23, 15),
        ),
      );
      await _waitForHistoryState(
        container,
        (state) => state.asData?.value.first.partyId == 'party-2',
      );

      final state = container.read(historyPageControllerProvider).requireValue;
      expect(state.first.partyId, 'party-2');
      expect(state.first.lastMessage?.content, '新しいメッセージ');
      expect(
        state.first.lastMessage?.sentAt,
        DateTime.utc(2026, 4, 23, 15),
      );
      verify(repository.listHistorySummaries()).called(1);
    });

    test('未知partyのeventでは履歴一覧をrefreshする', () async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        return callCount == 1 ? _firstHistories : _secondHistories;
      });
      final chatRepository = FakeChatRepository();
      addTearDown(chatRepository.close);
      final container = ProviderContainer(
        overrides: [
          historyRepositoryProvider.overrideWithValue(repository),
          chatRepositoryProvider.overrideWithValue(chatRepository),
          currentUserIdProvider.overrideWithValue('user-1'),
        ],
      );
      addTearDown(container.dispose);
      final subscription = _keepAliveController(container);
      addTearDown(subscription.close);

      await container.read(historyPageControllerProvider.future);

      chatRepository.addEvent(
        _message(messageId: 'message-new', partyId: 'party-3'),
      );
      await _waitForHistoryState(
        container,
        (state) => state.asData?.value == _secondHistories,
      );

      verify(repository.listHistorySummaries()).called(2);
    });

    test('message event再接続成功時に履歴一覧をrefreshする', () async {
      final repository = MockHistoryRepository();
      var callCount = 0;
      when(repository.listHistorySummaries()).thenAnswer((_) async {
        callCount += 1;
        return callCount == 1 ? _firstHistories : _secondHistories;
      });
      final firstController = StreamController<ChatMessage>();
      final secondController = StreamController<ChatMessage>();
      var watchCount = 0;
      final chatRepository = FakeChatRepository(
        watchStreamFactory: () {
          watchCount += 1;
          return watchCount == 1
              ? firstController.stream
              : secondController.stream;
        },
      );
      addTearDown(chatRepository.close);
      addTearDown(firstController.close);
      addTearDown(secondController.close);
      final container = ProviderContainer(
        overrides: [
          historyRepositoryProvider.overrideWithValue(repository),
          chatRepositoryProvider.overrideWithValue(chatRepository),
          currentUserIdProvider.overrideWithValue('user-1'),
        ],
      );
      addTearDown(container.dispose);
      final subscription = _keepAliveController(container);
      addTearDown(subscription.close);

      await container.read(historyPageControllerProvider.future);
      firstController.addError(const NetworkException(message: 'HTTP 504'));

      await Future<void>.delayed(
        const Duration(seconds: 1, milliseconds: 50),
      );
      await _waitForHistoryState(
        container,
        (state) => state.asData?.value == _secondHistories,
      );

      verify(repository.listHistorySummaries()).called(2);
    });
  });

  group('異常系', () {
    test('初回取得失敗時にstatus codeをdebugPrintする', () async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenThrow(
        const NotFoundException(message: 'HTTP 404'),
      );
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(historyPageControllerProvider.future),
        throwsA(isA<NotFoundException>()),
      );

      final joinedLogs = debugLogs.join('\n');
      expect(joinedLogs, contains('HistoryPageController load failed'));
      expect(joinedLogs, contains('type: NotFoundException'));
      expect(joinedLogs, contains('statusCode: 404'));
      expect(joinedLogs, contains('message: HTTP 404'));
    });

    test('status codeがない失敗ではstatusCodeをdebugPrintしない', () async {
      final repository = MockHistoryRepository();
      when(repository.listHistorySummaries()).thenThrow(
        const NetworkException(message: 'raw socket error'),
      );
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(historyPageControllerProvider.future),
        throwsA(isA<NetworkException>()),
      );

      final joinedLogs = debugLogs.join('\n');
      expect(joinedLogs, contains('type: NetworkException'));
      expect(joinedLogs, contains('message: raw socket error'));
      expect(joinedLogs, isNot(contains('statusCode:')));
    });
  });
}

ProviderSubscription<AsyncValue<List<HistorySummary>>> _keepAliveController(
  ProviderContainer container,
) {
  return container.listen(
    historyPageControllerProvider,
    (_, _) {},
    fireImmediately: true,
  );
}

ProviderSubscription<MessageEventsState> _keepAliveMessageEvents(
  ProviderContainer container,
) {
  return container.listen(
    messageEventsControllerProvider,
    (_, _) {},
    fireImmediately: true,
  );
}

Future<void> _waitForHistoryState(
  ProviderContainer container,
  bool Function(AsyncValue<List<HistorySummary>> state) matcher,
) async {
  for (var i = 0; i < 120; i++) {
    final currentState = container.read(historyPageControllerProvider);
    if (matcher(currentState)) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  fail('Timed out waiting for history page controller state.');
}

Future<void> _waitForMessageEventsState(
  ProviderContainer container,
  bool Function(MessageEventsState state) matcher,
) async {
  for (var i = 0; i < 120; i++) {
    final currentState = container.read(messageEventsControllerProvider);
    if (matcher(currentState)) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  fail('Timed out waiting for message events state.');
}

final _firstHistories = <HistorySummary>[
  HistorySummary(
    partyId: 'party-1',
    partyCreatedAt: DateTime(2026, 4, 23, 12),
    lastMessage: HistoryLastMessage(
      content: '最初のメッセージ',
      sentAt: DateTime(2026, 4, 23, 13),
    ),
  ),
  HistorySummary(
    partyId: 'party-2',
    partyCreatedAt: DateTime(2026, 4, 22, 12),
    lastMessage: HistoryLastMessage(
      content: '二つ目のメッセージ',
      sentAt: DateTime(2026, 4, 22, 13),
    ),
  ),
];

final _secondHistories = <HistorySummary>[
  HistorySummary(
    partyId: 'party-2',
    partyCreatedAt: DateTime(2026, 4, 22, 12),
  ),
];

ChatMessage _message({
  required String messageId,
  String partyId = 'party-1',
  String content = 'こんにちは',
  DateTime? lastUpdatedAt,
}) {
  final timestamp = lastUpdatedAt ?? DateTime.utc(2026, 4, 24, 12);
  return ChatMessage(
    messageId: messageId,
    partyId: partyId,
    senderId: 'user-2',
    content: content,
    sentAt: timestamp,
    lastUpdatedAt: timestamp,
    isMine: false,
  );
}

final class FakeChatRepository implements ChatRepository {
  FakeChatRepository({this.watchStreamFactory}) {
    _messageEventsController = StreamController<ChatMessage>.broadcast();
  }

  final Stream<ChatMessage> Function()? watchStreamFactory;
  late final StreamController<ChatMessage> _messageEventsController;

  void addEvent(ChatMessage message) {
    _messageEventsController.add(message);
  }

  Future<void> close() {
    return _messageEventsController.close();
  }

  @override
  Future<List<ChatMessage>> listPartyMessages({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  }) {
    throw UnimplementedError('listPartyMessages is not used in this test');
  }

  @override
  Future<List<ChatParticipant>> listPartyParticipants({
    required String partyId,
  }) {
    throw UnimplementedError('listPartyParticipants is not used in this test');
  }

  @override
  Future<ChatMessage> sendPartyMessage({
    required String partyId,
    required String content,
    required String currentUserId,
  }) {
    throw UnimplementedError('sendPartyMessage is not used in this test');
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({required String currentUserId}) {
    return watchStreamFactory?.call() ?? _messageEventsController.stream;
  }
}
