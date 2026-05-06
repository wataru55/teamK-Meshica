import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_chat_repository.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';

void main() {
  group('MockChatRepository', () {
    test('会話履歴と参加者一覧を返す', () async {
      final repository = MockChatRepository();

      final messages = await repository.listPartyMessages(
        partyId: MockAppData.sampleGroupId,
        currentUserId: MockAppData.currentUserId,
      );
      final participants = await repository.listPartyParticipants(
        partyId: MockAppData.sampleGroupId,
      );

      expect(messages, hasLength(3));
      expect(
        messages.map((message) => message.messageId).toList(),
        <String>['mock-message-1', 'mock-message-2', 'mock-message-3'],
      );
      expect(messages[1].isMine, isTrue);
      expect(participants, hasLength(4));
    });

    test('sendPartyMessageでメッセージを追加し、購読streamにも流す', () async {
      final repository = MockChatRepository();
      final eventExpectation = expectLater(
        repository.watchMyMessageEvents(
          currentUserId: MockAppData.currentUserId,
        ),
        emits(
          isA<ChatMessage>()
              .having(
                (message) => message.content,
                'content',
                '送信テストです',
              )
              .having((message) => message.isMine, 'isMine', isTrue),
        ),
      );

      final sentMessage = await repository.sendPartyMessage(
        partyId: MockAppData.sampleGroupId,
        content: '送信テストです',
        currentUserId: MockAppData.currentUserId,
      );

      await eventExpectation;
      expect(sentMessage.content, '送信テストです');
      expect(sentMessage.isMine, isTrue);

      final messages = await repository.listPartyMessages(
        partyId: MockAppData.sampleGroupId,
        currentUserId: MockAppData.currentUserId,
      );
      expect(
        messages.map((message) => message.messageId),
        contains(sentMessage.messageId),
      );
    });

    test('addBotMessageでbotメッセージを追加し、購読streamにも流す', () async {
      final repository = MockChatRepository();
      final eventExpectation = expectLater(
        repository.watchMyMessageEvents(
          currentUserId: MockAppData.currentUserId,
        ),
        emits(
          isA<ChatMessage>()
              .having(
                (message) => message.content,
                'content',
                '3件の飲食店が見つかりました。',
              )
              .having((message) => message.isMine, 'isMine', isFalse),
        ),
      );

      repository.addBotMessage(
        partyId: MockAppData.sampleGroupId,
        content: '3件の飲食店が見つかりました。',
      );

      await eventExpectation;
      final messages = await repository.listPartyMessages(
        partyId: MockAppData.sampleGroupId,
        currentUserId: MockAppData.currentUserId,
      );
      expect(
        messages.map((message) => message.content),
        contains('3件の飲食店が見つかりました。'),
      );
      expect(messages.last.isBot, isTrue);
    });
  });
}
