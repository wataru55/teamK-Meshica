import 'dart:async';
import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/chat_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/chat_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';

void main() {
  group('ChatPageController', () {
    late FakeChatRepository repository;
    late ProviderContainer container;
    late ChatPageControllerProvider provider;

    setUp(() {
      repository = FakeChatRepository(
        messagesResult: [_message(messageId: 'message-1')],
        participantsResult: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      container = ProviderContainer(
        overrides: [
          chatRepositoryProvider.overrideWithValue(repository),
          currentUserIdProvider.overrideWithValue('user-1'),
        ],
      );
      provider = chatPageControllerProvider(
        partyId: 'party-1',
        currentUserId: 'user-1',
      );
    });

    tearDown(() async {
      container.dispose();
      await repository.close();
    });

    group('正常系', () {
      test('初回表示で履歴と参加者を取得し、購読を開始する', () async {
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);

        final state = await container.read(provider.future);

        expect(repository.listPartyMessagesCallCount, 1);
        expect(repository.listPartyParticipantsCallCount, 1);
        expect(repository.watchMyMessageEventsCallCount, 1);
        expect(repository.lastListPartyMessagesPartyId, 'party-1');
        expect(repository.lastListPartyMessagesCurrentUserId, 'user-1');
        expect(repository.lastListPartyMessagesLimit, 50);
        expect(repository.lastListPartyMessagesBeforeMessageId, isNull);
        expect(repository.lastListPartyParticipantsPartyId, 'party-1');
        expect(state.messages.map((message) => message.messageId), [
          'message-1',
        ]);
        expect(state.participants, hasLength(2));
        expect(state.streamStatus, ChatStreamStatus.connected);
      });

      test('初期状態の公開直前に届いた購読イベントも一覧へ反映する', () async {
        final messageEventsController = StreamController<ChatMessage>.broadcast(
          sync: true,
        );
        addTearDown(messageEventsController.close);
        repository.watchStream = messageEventsController.stream;
        repository.messagesResult = _EventSchedulingMessageList(
          [_message(messageId: 'message-1')],
          () {
            messageEventsController.add(
              _message(
                messageId: 'message-2',
                sentAt: DateTime.utc(2026, 4, 24, 3, 1),
              ),
            );
          },
        );
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);

        await _waitForChatState(
          container,
          provider,
          (state) => state.asData?.value.messages.length == 2,
        );

        final state = container.read(provider).requireValue;
        expect(state.messages.map((message) => message.messageId), [
          'message-1',
          'message-2',
        ]);
      });

      test('購読イベントのうち表示中partyの新着だけを重複排除して反映する', () async {
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        await container.read(provider.future);

        repository.addEvent(_message(messageId: 'message-2'));
        repository.addEvent(_message(messageId: 'message-2'));
        repository.addEvent(
          _message(messageId: 'message-other', partyId: 'party-2'),
        );
        await _waitForChatState(
          container,
          provider,
          (state) => state.asData?.value.messages.length == 2,
        );

        final state = container.read(provider).requireValue;
        expect(state.messages.map((message) => message.messageId), [
          'message-1',
          'message-2',
        ]);
        expect(
          state.messageListUpdateSource,
          ChatMessageListUpdateSource.appended,
        );
      });

      test('stream再接続後に最新メッセージを取得して取りこぼしを補完する', () async {
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        await container.read(provider.future);

        repository.addError(const NetworkException(message: 'HTTP 504'));
        await _waitForChatState(
          container,
          provider,
          (state) =>
              state.asData?.value.streamStatus == ChatStreamStatus.reconnecting,
        );
        repository.messagesResult = [
          _message(messageId: 'message-1'),
          _message(
            messageId: 'message-2',
            sentAt: DateTime.utc(2026, 4, 24, 3, 1),
          ),
        ];

        await Future<void>.delayed(
          const Duration(seconds: 1, milliseconds: 50),
        );
        await _waitForChatState(
          container,
          provider,
          (state) =>
              state.asData?.value.messages.length == 2 &&
              state.asData?.value.streamStatus == ChatStreamStatus.connected,
        );

        final state = container.read(provider).requireValue;
        expect(repository.watchMyMessageEventsCallCount, 2);
        expect(repository.listPartyMessagesCallCount, 2);
        expect(state.messages.map((message) => message.messageId), [
          'message-1',
          'message-2',
        ]);
        expect(
          state.messageListUpdateSource,
          ChatMessageListUpdateSource.appended,
        );
      });

      test('送信成功時に確定メッセージを一覧へ追加する', () async {
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        await container.read(provider.future);
        repository.sendMessageResult = _message(
          messageId: 'message-2',
          senderId: 'user-1',
          content: 'ランチ行きましょう',
          isMine: true,
        );

        final sent = await container
            .read(provider.notifier)
            .sendMessage(content: ' ランチ行きましょう ');

        final state = container.read(provider).requireValue;
        expect(sent, isTrue);
        expect(repository.sendPartyMessageCallCount, 1);
        expect(repository.lastSendContent, 'ランチ行きましょう');
        expect(state.isSending, isFalse);
        expect(state.sendError, isNull);
        expect(state.messages.map((message) => message.messageId), [
          'message-1',
          'message-2',
        ]);
      });

      test('一覧先頭到達時に最古messageIdで過去メッセージを追加する', () async {
        repository.messagesResult = List<ChatMessage>.generate(50, (index) {
          return _message(
            messageId: 'message-${index + 2}',
            sentAt: DateTime.utc(2026, 4, 24, 4, index),
          );
        });
        repository.olderMessagesResult = [
          _message(
            messageId: 'message-1',
            sentAt: DateTime.utc(2026, 4, 24, 3),
          ),
        ];
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        await container.read(provider.future);

        await container.read(provider.notifier).loadOlderMessages();

        final state = container.read(provider).requireValue;
        expect(repository.lastListPartyMessagesBeforeMessageId, 'message-2');
        expect(state.messages.first.messageId, 'message-1');
        expect(state.messages[1].messageId, 'message-2');
        expect(
          state.messageListUpdateSource,
          ChatMessageListUpdateSource.prepended,
        );
      });
    });

    group('異常系', () {
      test('購読開始で通信失敗しても初期表示を維持して再接続表示にする', () async {
        repository.watchError = const NetworkException(message: 'HTTP 504');
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);

        final state = await container.read(provider.future);

        expect(repository.watchMyMessageEventsCallCount, 1);
        expect(state.messages.map((message) => message.messageId), [
          'message-1',
        ]);
        expect(state.streamStatus, ChatStreamStatus.reconnecting);
      });

      test('購読streamが通信失敗で切れても画面stateを維持して再接続表示にする', () async {
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        await container.read(provider.future);

        repository.addError(const NetworkException(message: 'HTTP 504'));
        await _waitForChatState(
          container,
          provider,
          (state) =>
              state.asData?.value.streamStatus == ChatStreamStatus.reconnecting,
        );

        final state = container.read(provider).requireValue;
        expect(state.messages.map((message) => message.messageId), [
          'message-1',
        ]);
        expect(state.streamStatus, ChatStreamStatus.reconnecting);
      });

      test('画面破棄時の購読cancelが通信失敗しても未処理例外にしない', () async {
        var cancelCount = 0;
        final messageEventsController = StreamController<ChatMessage>(
          onCancel: () {
            cancelCount += 1;
            return Future<void>.error(
              const NetworkException(message: 'HTTP 504'),
            );
          },
        );
        addTearDown(messageEventsController.close);
        repository.watchStream = messageEventsController.stream;
        final subscription = _keepAliveController(container, provider);
        await container.read(provider.future);

        subscription.close();
        await container.pump();

        expect(cancelCount, 1);
      });

      test('画面破棄後に購読開始中の通信失敗が届いても未処理例外にしない', () async {
        repository.watchStream = (() async* {
          await Future<void>.delayed(Duration.zero);
          throw const NetworkException(message: 'HTTP 504');
          // ignore: dead_code
          yield _message(messageId: 'unreachable');
        })();
        final subscription = _keepAliveController(container, provider);
        await container.read(provider.future);

        subscription.close();
        await container.pump();

        expect(repository.watchMyMessageEventsCallCount, 1);
      });

      test('送信失敗時は入力保持用に一覧を維持してエラーだけを保持する', () async {
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        await container.read(provider.future);
        repository.sendError = const NetworkException(message: 'offline');

        final sent = await container
            .read(provider.notifier)
            .sendMessage(content: 'ランチ行きましょう');

        final state = container.read(provider).requireValue;
        expect(sent, isFalse);
        expect(state.messages.map((message) => message.messageId), [
          'message-1',
        ]);
        expect(state.isSending, isFalse);
        expect(state.sendError, isA<NetworkException>());
      });

      test('過去メッセージ取得失敗時は重複呼び出しを含めてエラーをstateに閉じ込める', () async {
        repository.messagesResult = List<ChatMessage>.generate(50, (index) {
          return _message(
            messageId: 'message-${index + 1}',
            sentAt: DateTime.utc(2026, 4, 24, 4, index),
          );
        });
        final olderMessagesCompleter = Completer<List<ChatMessage>>();
        repository.olderMessagesCompleter = olderMessagesCompleter;
        final subscription = _keepAliveController(container, provider);
        addTearDown(subscription.close);
        await container.read(provider.future);

        final notifier = container.read(provider.notifier);
        final firstLoad = notifier.loadOlderMessages();
        final secondLoad = notifier.loadOlderMessages();
        olderMessagesCompleter.completeError(
          const NetworkException(message: 'offline'),
        );

        await expectLater(Future.wait([firstLoad, secondLoad]), completes);
        final state = container.read(provider).requireValue;
        expect(repository.listPartyMessagesCallCount, 2);
        expect(state.messages, hasLength(50));
        expect(state.isLoadingMore, isFalse);
        expect(state.loadMoreError, isA<NetworkException>());
        expect(
          state.messageListUpdateSource,
          ChatMessageListUpdateSource.unchanged,
        );
      });
    });
  });
}

ProviderSubscription<AsyncValue<ChatPageState>> _keepAliveController(
  ProviderContainer container,
  ChatPageControllerProvider provider,
) {
  return container.listen(provider, (_, _) {}, fireImmediately: true);
}

Future<void> _waitForChatState(
  ProviderContainer container,
  ChatPageControllerProvider provider,
  bool Function(AsyncValue<ChatPageState> state) matcher,
) async {
  for (var i = 0; i < 100; i++) {
    final currentState = container.read(provider);
    if (matcher(currentState)) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 10));
  }

  fail('Timed out waiting for chat page controller state.');
}

ChatMessage _message({
  required String messageId,
  String partyId = 'party-1',
  String senderId = 'user-2',
  String content = 'よろしくお願いします',
  DateTime? sentAt,
  bool isMine = false,
}) {
  final timestamp = sentAt ?? DateTime.utc(2026, 4, 24, 3);
  return ChatMessage(
    messageId: messageId,
    partyId: partyId,
    senderId: senderId,
    content: content,
    sentAt: timestamp,
    lastUpdatedAt: timestamp,
    isMine: isMine,
  );
}

final class _EventSchedulingMessageList extends ListBase<ChatMessage> {
  _EventSchedulingMessageList(this._messages, this._onFirstRead);

  final List<ChatMessage> _messages;
  final void Function() _onFirstRead;
  var _hasScheduledEvent = false;

  @override
  int get length => _messages.length;

  @override
  set length(int newLength) {
    _messages.length = newLength;
  }

  @override
  ChatMessage operator [](int index) {
    if (!_hasScheduledEvent) {
      _hasScheduledEvent = true;
      _onFirstRead();
    }

    return _messages[index];
  }

  @override
  void operator []=(int index, ChatMessage value) {
    _messages[index] = value;
  }
}

final class FakeChatRepository implements ChatRepository {
  FakeChatRepository({
    required List<ChatMessage> messagesResult,
    required this.participantsResult,
  }) : messagesResult = List<ChatMessage>.from(messagesResult) {
    _messageEventsController = StreamController<ChatMessage>.broadcast(
      onCancel: () {
        messageEventsCancelCount += 1;
      },
    );
  }

  List<ChatMessage> messagesResult;
  List<ChatMessage> olderMessagesResult = const <ChatMessage>[];
  Completer<List<ChatMessage>>? olderMessagesCompleter;
  ChatMessage? sendMessageResult;
  Object? sendError;
  Object? watchError;
  Stream<ChatMessage>? watchStream;
  final List<ChatParticipant> participantsResult;
  late final StreamController<ChatMessage> _messageEventsController;

  int listPartyMessagesCallCount = 0;
  int listPartyParticipantsCallCount = 0;
  int sendPartyMessageCallCount = 0;
  int watchMyMessageEventsCallCount = 0;
  int messageEventsCancelCount = 0;
  String? lastListPartyMessagesPartyId;
  String? lastListPartyMessagesCurrentUserId;
  int? lastListPartyMessagesLimit;
  String? lastListPartyMessagesBeforeMessageId;
  String? lastListPartyParticipantsPartyId;
  String? lastSendContent;

  void addEvent(ChatMessage message) {
    _messageEventsController.add(message);
  }

  void addError(Object error) {
    _messageEventsController.addError(error);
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
  }) async {
    listPartyMessagesCallCount += 1;
    lastListPartyMessagesPartyId = partyId;
    lastListPartyMessagesCurrentUserId = currentUserId;
    lastListPartyMessagesLimit = limit;
    lastListPartyMessagesBeforeMessageId = beforeMessageId;

    final olderMessagesCompleter = this.olderMessagesCompleter;
    if (beforeMessageId != null && olderMessagesCompleter != null) {
      return olderMessagesCompleter.future;
    }

    return beforeMessageId == null ? messagesResult : olderMessagesResult;
  }

  @override
  Future<List<ChatParticipant>> listPartyParticipants({
    required String partyId,
  }) async {
    listPartyParticipantsCallCount += 1;
    lastListPartyParticipantsPartyId = partyId;
    return participantsResult;
  }

  @override
  Future<ChatMessage> sendPartyMessage({
    required String partyId,
    required String content,
    required String currentUserId,
  }) async {
    sendPartyMessageCallCount += 1;
    lastSendContent = content;
    final error = sendError;
    if (error is Exception) {
      throw error;
    }

    return sendMessageResult ??
        _message(
          messageId: 'message-sent',
          senderId: currentUserId,
          content: content,
          isMine: true,
        );
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({required String currentUserId}) {
    watchMyMessageEventsCallCount += 1;
    final error = watchError;
    if (error is Exception) {
      throw error;
    }

    return watchStream ?? _messageEventsController.stream;
  }
}
