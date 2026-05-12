import 'dart:async';

import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';

final class MockChatRepository implements ChatRepository {
  MockChatRepository()
    : _messages = _buildDefaultMessages(),
      _participants = _buildDefaultParticipants();

  final List<ChatMessage> _messages;
  final List<ChatParticipant> _participants;
  final StreamController<ChatMessage> _messageEvents =
      StreamController<ChatMessage>.broadcast();

  int _nextMessageSequence = 100;

  @override
  Future<List<ChatMessage>> listPartyMessages({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  }) async {
    await Future<void>.delayed(mockRepositoryLatency);

    final partyMessages =
        _messages.where((message) => message.partyId == partyId).toList()
          ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    final beforeIndex = beforeMessageId == null
        ? partyMessages.length
        : partyMessages.indexWhere(
            (message) => message.messageId == beforeMessageId,
          );
    final endIndex = beforeIndex < 0 ? 0 : beforeIndex;
    final startIndex = (endIndex - limit).clamp(0, endIndex).toInt();

    return partyMessages
        .sublist(startIndex, endIndex)
        .map(
          (message) => message.copyWith(
            isMine: _isMine(message, currentUserId: currentUserId),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<ChatParticipant>> listPartyParticipants({
    required String partyId,
  }) async {
    await Future<void>.delayed(mockRepositoryLatency);

    return List<ChatParticipant>.unmodifiable(_participants);
  }

  @override
  Future<ChatMessage> sendPartyMessage({
    required String partyId,
    required String content,
    required String currentUserId,
  }) async {
    await Future<void>.delayed(mockRepositoryLatency);

    final now = DateTime.now().toUtc();
    final message = ChatMessage(
      messageId: 'mock-message-${_nextMessageSequence++}',
      partyId: partyId,
      senderId: currentUserId,
      content: content,
      sentAt: now,
      lastUpdatedAt: now,
      isMine: true,
    );

    _messages.add(message);
    _messageEvents.add(message);
    return message;
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({required String currentUserId}) {
    return _messageEvents.stream.map(
      (message) => message.copyWith(
        isMine: _isMine(message, currentUserId: currentUserId),
      ),
    );
  }

  /// mock の目的地レコメンド bot メッセージを会話 stream に流します。
  void addBotMessage({
    required String partyId,
    required String content,
    String? ogpImageUrl,
    String? ogpImageDescription,
  }) {
    final now = DateTime.now().toUtc();
    final message = ChatMessage(
      messageId: 'mock-bot-message-${_nextMessageSequence++}',
      partyId: partyId,
      senderId: 'mock-bot',
      isBot: true,
      content: content,
      ogpImageUrl: ogpImageUrl,
      ogpImageDescription: ogpImageDescription,
      sentAt: now,
      lastUpdatedAt: now,
      isMine: false,
    );

    _messages.add(message);
    _messageEvents.add(message);
  }

  bool _isMine(ChatMessage message, {required String currentUserId}) {
    return !message.isBot && message.senderId == currentUserId;
  }
}

List<ChatMessage> _buildDefaultMessages() {
  final base = DateTime.utc(2026, 4, 24, 3);

  return <ChatMessage>[
    ChatMessage(
      messageId: 'mock-message-1',
      partyId: MockAppData.sampleGroupId,
      senderId: MockAppData.otherUserId,
      content: 'お昼どこにしましょう？',
      sentAt: base,
      lastUpdatedAt: base,
      isMine: false,
    ),
    ChatMessage(
      messageId: 'mock-message-2',
      partyId: MockAppData.sampleGroupId,
      senderId: MockAppData.currentUserId,
      content: '駅近くの和食、良さそうです。',
      sentAt: base.add(const Duration(minutes: 3)),
      lastUpdatedAt: base.add(const Duration(minutes: 3)),
      isMine: true,
    ),
    ChatMessage(
      messageId: 'mock-message-3',
      partyId: MockAppData.sampleGroupId,
      senderId: 'mock-user-3',
      content: '12:30 なら行けます！',
      sentAt: base.add(const Duration(minutes: 8)),
      lastUpdatedAt: base.add(const Duration(minutes: 8)),
      isMine: false,
    ),
  ];
}

List<ChatParticipant> _buildDefaultParticipants() {
  return const <ChatParticipant>[
    ChatParticipant(
      userId: MockAppData.currentUserId,
      name: 'Mock Taro',
      avatarImageUrl: MockAppData.currentUserAvatarUrl,
    ),
    ChatParticipant(
      userId: MockAppData.otherUserId,
      name: 'Mock Hanako',
      avatarImageUrl: MockAppData.otherUserAvatarUrl,
    ),
    ChatParticipant(userId: 'mock-user-3', name: 'Mock Jiro'),
    ChatParticipant(userId: 'mock-user-4', name: 'Mock Saburo'),
  ];
}
