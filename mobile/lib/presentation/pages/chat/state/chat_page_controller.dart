import 'dart:async';

import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/state/chat_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/message_events/message_events_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat_page_controller.g.dart';

const _chatMessagePageSize = 50;

/// `ChatPageController` の自動リトライを無効化します。
Duration? _disableAutoRetry(int _, Object _) => null;

/// `ChatPage` の初期取得、購読、送信、追加取得を扱う controller です。
@Riverpod(retry: _disableAutoRetry)
class ChatPageController extends _$ChatPageController {
  Future<void>? _loadMoreOperation;
  final List<ChatMessage> _pendingMessageEvents = <ChatMessage>[];
  bool _hasPendingMessageEventsFlushListener = false;
  bool _hasMessageEventsListener = false;
  int _lastHandledMessageEventSequence = 0;
  ChatStreamStatus _streamStatus = ChatStreamStatus.connecting;

  /// チャット画面の初期状態を取得し、共有メッセージイベント購読を監視します。
  @override
  Future<ChatPageState> build({
    required String partyId,
    required String currentUserId,
  }) async {
    _ensurePendingMessageEventsFlushListener();
    _ensureMessageEventsListener();

    return _loadInitialState();
  }

  /// 初期取得と購読をまとめてやり直します。
  Future<void> retry() async {
    _pendingMessageEvents.clear();
    _streamStatus = ChatStreamStatus.connecting;

    state = const AsyncLoading<ChatPageState>();
    state = await AsyncValue.guard(_loadInitialState);
  }

  /// 一覧先頭到達時に過去メッセージを追加取得します。
  Future<void> loadOlderMessages() {
    final loadMoreOperation = _loadMoreOperation;
    if (loadMoreOperation != null) {
      return loadMoreOperation;
    }

    late final Future<void> operation;
    operation = (() async {
      try {
        await _loadOlderMessagesInternal();
      } on Exception catch (error) {
        final latestState = state.asData?.value;
        if (latestState != null && ref.mounted) {
          state = AsyncValue.data(
            latestState.copyWith(
              isLoadingMore: false,
              loadMoreError: error,
              messageListUpdateSource: ChatMessageListUpdateSource.unchanged,
            ),
          );
        }
      } finally {
        if (identical(_loadMoreOperation, operation)) {
          _loadMoreOperation = null;
        }
      }
    })();
    _loadMoreOperation = operation;
    return operation;
  }

  /// 入力されたメッセージを送信します。
  Future<bool> sendMessage({required String content}) async {
    final normalizedContent = content.trim();
    final currentState = state.asData?.value;
    if (currentState == null ||
        currentState.isSending ||
        normalizedContent.isEmpty) {
      return false;
    }

    state = AsyncValue.data(
      currentState.copyWith(
        isSending: true,
        sendError: null,
        messageListUpdateSource: ChatMessageListUpdateSource.unchanged,
      ),
    );

    try {
      final sentMessage = await ref
          .read(sendPartyMessageUseCaseProvider)
          .execute(
            partyId: partyId,
            content: normalizedContent,
            currentUserId: currentUserId,
          );
      if (!ref.mounted) {
        return false;
      }

      _mergeConfirmedMessage(sentMessage);
      return true;
    } on Exception catch (error) {
      final latestState = state.asData?.value;
      if (latestState != null && ref.mounted) {
        state = AsyncValue.data(
          latestState.copyWith(
            isSending: false,
            sendError: error,
            messageListUpdateSource: ChatMessageListUpdateSource.unchanged,
          ),
        );
      }
      return false;
    }
  }

  /// 送信エラーのインライン表示を消します。
  void clearSendError() {
    final currentState = state.asData?.value;
    if (currentState == null || currentState.sendError == null) {
      return;
    }

    state = AsyncValue.data(currentState.copyWith(sendError: null));
  }

  /// 初期メッセージと購読開始前後に届いたイベントを統合した初期状態を作ります。
  Future<ChatPageState> _loadInitialState() async {
    final result = await ref
        .read(loadChatUseCaseProvider)
        .execute(
          partyId: partyId,
          currentUserId: currentUserId,
          limit: _chatMessagePageSize,
        );
    final pendingEvents = _pendingMessageEvents
        .where((message) => message.partyId == partyId)
        .toList(growable: false);
    _pendingMessageEvents.clear();

    return ChatPageState(
      partyId: partyId,
      currentUserId: currentUserId,
      messages: _mergeMessages(<ChatMessage>[
        ...result.messages,
        ...pendingEvents,
      ]),
      participants: result.participants,
      hasReachedOldest: result.messages.length < _chatMessagePageSize,
      streamStatus: _streamStatus,
      messageListUpdateSource: ChatMessageListUpdateSource.initialLoad,
    );
  }

  /// 初期状態公開直後に、公開直前へ滑り込んだ stream event を反映します。
  void _ensurePendingMessageEventsFlushListener() {
    if (_hasPendingMessageEventsFlushListener) {
      return;
    }

    _hasPendingMessageEventsFlushListener = true;
    listenSelf((_, next) {
      if (next.asData == null) {
        return;
      }

      _flushPendingMessageEvents();
    });
  }

  void _flushPendingMessageEvents() {
    if (_pendingMessageEvents.isEmpty || !ref.mounted) {
      return;
    }

    final pendingEvents = _pendingMessageEvents.toList(growable: false);
    _pendingMessageEvents.clear();
    _mergeIncomingMessages(
      pendingEvents,
      streamStatus: _streamStatus,
    );
  }

  /// 現在の最古メッセージより前の履歴を取得し、一覧の先頭へ追加します。
  Future<void> _loadOlderMessagesInternal() async {
    final currentState = state.asData?.value;
    if (currentState == null || !currentState.canLoadMore) {
      return;
    }

    final beforeMessageId = currentState.messages.first.messageId;
    state = AsyncValue.data(
      currentState.copyWith(
        isLoadingMore: true,
        loadMoreError: null,
        messageListUpdateSource: ChatMessageListUpdateSource.unchanged,
      ),
    );

    final olderMessages = await ref
        .read(listPartyMessagesUseCaseProvider)
        .execute(
          partyId: partyId,
          currentUserId: currentUserId,
          limit: _chatMessagePageSize,
          beforeMessageId: beforeMessageId,
        );
    if (!ref.mounted) {
      return;
    }

    final latestState = state.asData?.value;
    if (latestState == null) {
      return;
    }

    final nextMessages = _mergeMessages(<ChatMessage>[
      ...olderMessages,
      ...latestState.messages,
    ]);
    state = AsyncValue.data(
      latestState.copyWith(
        messages: nextMessages,
        isLoadingMore: false,
        hasReachedOldest: olderMessages.length < _chatMessagePageSize,
        loadMoreError: null,
        messageListUpdateSource: olderMessages.isEmpty
            ? ChatMessageListUpdateSource.unchanged
            : ChatMessageListUpdateSource.prepended,
      ),
    );
  }

  /// session scope の共有メッセージイベントを監視します。
  void _ensureMessageEventsListener() {
    if (_hasMessageEventsListener) {
      return;
    }

    _hasMessageEventsListener = true;
    ref.listen<MessageEventsState>(
      messageEventsControllerProvider,
      _handleMessageEventsState,
      fireImmediately: true,
    );
  }

  /// 共有購読状態を chat 画面状態へ反映します。
  void _handleMessageEventsState(
    MessageEventsState? previous,
    MessageEventsState next,
  ) {
    final streamStatus = next.status.toChatStreamStatus();
    _streamStatus = streamStatus;
    _setStreamStatus(streamStatus);

    if (previous?.status == MessageEventsStatus.reconnecting &&
        next.status == MessageEventsStatus.connected) {
      _catchUpLatestMessages().ignore();
    }

    final latestMessage = next.latestMessage;
    if (latestMessage == null ||
        next.eventSequence <= _lastHandledMessageEventSequence) {
      return;
    }

    _lastHandledMessageEventSequence = next.eventSequence;
    _mergeIncomingMessages(
      <ChatMessage>[latestMessage],
      streamStatus: streamStatus,
    );
  }

  /// 送信成功で確定したメッセージを一覧へ統合し、送信中状態を解除します。
  void _mergeConfirmedMessage(ChatMessage message) {
    final latestState = state.asData?.value;
    if (latestState == null) {
      return;
    }

    if (message.partyId != partyId) {
      state = AsyncValue.data(latestState.copyWith(isSending: false));
      return;
    }

    final nextMessages = _mergeMessages(<ChatMessage>[
      ...latestState.messages,
      message,
    ]);
    state = AsyncValue.data(
      latestState.copyWith(
        messages: nextMessages,
        isSending: false,
        sendError: null,
        messageListUpdateSource: ChatMessageListUpdateSource.appended,
      ),
    );
  }

  /// 再接続直後に最新メッセージを取得し、切断中の取りこぼしを補完します。
  Future<void> _catchUpLatestMessages() async {
    try {
      final latestMessages = await ref
          .read(listPartyMessagesUseCaseProvider)
          .execute(
            partyId: partyId,
            currentUserId: currentUserId,
            limit: _chatMessagePageSize,
          );
      if (!ref.mounted) {
        return;
      }

      _mergeIncomingMessages(
        latestMessages,
        streamStatus: _streamStatus,
      );
    } on Exception {
      if (ref.mounted) {
        _setStreamStatus(_streamStatus);
      }
    }
  }

  /// stream イベントまたは補完取得したメッセージを現在の状態へ統合します。
  void _mergeIncomingMessages(
    Iterable<ChatMessage> incomingMessages, {
    required ChatStreamStatus streamStatus,
  }) {
    final targetMessages = incomingMessages
        .where((message) => message.partyId == partyId)
        .toList(growable: false);
    if (targetMessages.isEmpty) {
      return;
    }

    final currentState = state.asData?.value;
    if (currentState == null) {
      _pendingMessageEvents.addAll(targetMessages);
      return;
    }

    final nextMessages = _mergeMessages(<ChatMessage>[
      ...currentState.messages,
      ...targetMessages,
    ]);
    if (nextMessages.length == currentState.messages.length) {
      state = AsyncValue.data(
        currentState.copyWith(
          messages: nextMessages,
          streamStatus: streamStatus,
        ),
      );
      return;
    }

    state = AsyncValue.data(
      currentState.copyWith(
        messages: nextMessages,
        streamStatus: streamStatus,
        messageListUpdateSource: ChatMessageListUpdateSource.appended,
      ),
    );
  }

  /// 現在の画面状態が存在する場合だけ stream status を更新します。
  void _setStreamStatus(ChatStreamStatus streamStatus) {
    final currentState = state.asData?.value;
    if (currentState == null || !ref.mounted) {
      return;
    }

    state = AsyncValue.data(currentState.copyWith(streamStatus: streamStatus));
  }
}

extension on MessageEventsStatus {
  ChatStreamStatus toChatStreamStatus() {
    return switch (this) {
      MessageEventsStatus.connected => ChatStreamStatus.connected,
      MessageEventsStatus.reconnecting => ChatStreamStatus.reconnecting,
      MessageEventsStatus.idle ||
      MessageEventsStatus.connecting => ChatStreamStatus.connecting,
    };
  }
}

/// messageId で重複を除き、送信時刻と messageId で安定した昇順に並べます。
List<ChatMessage> _mergeMessages(List<ChatMessage> messages) {
  final messagesById = <String, ChatMessage>{};
  for (final message in messages) {
    messagesById[message.messageId] = message;
  }

  return messagesById.values.toList(growable: false)..sort((left, right) {
    final sentAtComparison = left.sentAt.compareTo(right.sentAt);
    if (sentAtComparison != 0) {
      return sentAtComparison;
    }

    return left.messageId.compareTo(right.messageId);
  });
}
