import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/chat_load_result.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/load_chat_use_case.dart';

void main() {
  group('正常系', () {
    test('partyIdとcurrentUserIdとlimitを使って初期表示データを束ねる', () async {
      final repository = FakeChatRepository(
        messagesResult: [
          ChatMessage(
            messageId: 'message-1',
            partyId: 'party-1',
            senderId: 'user-1',
            content: 'よろしくお願いします',
            sentAt: DateTime.utc(2026, 4, 24, 3, 0),
            lastUpdatedAt: DateTime.utc(2026, 4, 24, 3, 0),
            isMine: true,
          ),
        ],
        participantsResult: const [
          ChatParticipant(userId: 'user-1', name: 'Taro'),
          ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ],
      );
      final useCase = LoadChatUseCase(repository);

      final result = await useCase.execute(
        partyId: 'party-1',
        currentUserId: 'user-1',
      );

      expect(
        result,
        ChatLoadResult(
          messages: [
            ChatMessage(
              messageId: 'message-1',
              partyId: 'party-1',
              senderId: 'user-1',
              content: 'よろしくお願いします',
              sentAt: DateTime.utc(2026, 4, 24, 3, 0),
              lastUpdatedAt: DateTime.utc(2026, 4, 24, 3, 0),
              isMine: true,
            ),
          ],
          participants: const [
            ChatParticipant(userId: 'user-1', name: 'Taro'),
            ChatParticipant(userId: 'user-2', name: 'Hanako'),
          ],
        ),
      );
      expect(repository.listPartyMessagesCallCount, 1);
      expect(repository.listPartyParticipantsCallCount, 1);
      expect(repository.lastListPartyMessagesPartyId, 'party-1');
      expect(repository.lastListPartyMessagesCurrentUserId, 'user-1');
      expect(repository.lastListPartyMessagesLimit, 50);
      expect(repository.lastListPartyMessagesBeforeMessageId, isNull);
      expect(repository.lastListPartyParticipantsPartyId, 'party-1');
    });
  });
}

final class FakeChatRepository implements ChatRepository {
  FakeChatRepository({
    required this.messagesResult,
    required this.participantsResult,
  });

  final List<ChatMessage> messagesResult;
  final List<ChatParticipant> participantsResult;

  int listPartyMessagesCallCount = 0;
  int listPartyParticipantsCallCount = 0;
  String? lastListPartyMessagesPartyId;
  String? lastListPartyMessagesCurrentUserId;
  int? lastListPartyMessagesLimit;
  String? lastListPartyMessagesBeforeMessageId;
  String? lastListPartyParticipantsPartyId;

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
    return messagesResult;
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
  }) {
    throw UnimplementedError('sendPartyMessage is not used in this test');
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({required String currentUserId}) {
    throw UnimplementedError('watchMyMessageEvents is not used in this test');
  }
}
