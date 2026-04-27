import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/list_party_messages_use_case.dart';

void main() {
  group('正常系', () {
    test('初回取得ではbeforeMessageId未指定かつlimit=50で取得する', () async {
      final repository = FakeChatRepository(
        result: [
          ChatMessage(
            messageId: 'message-1',
            partyId: 'party-1',
            senderId: 'user-2',
            content: 'こんにちは',
            sentAt: DateTime.utc(2026, 4, 24, 2, 0),
            lastUpdatedAt: DateTime.utc(2026, 4, 24, 2, 0),
            isMine: false,
          ),
        ],
      );
      final useCase = ListPartyMessagesUseCase(repository);

      final result = await useCase.execute(
        partyId: 'party-1',
        currentUserId: 'user-1',
      );

      expect(result, repository.result);
      expect(repository.callCount, 1);
      expect(repository.lastPartyId, 'party-1');
      expect(repository.lastCurrentUserId, 'user-1');
      expect(repository.lastLimit, 50);
      expect(repository.lastBeforeMessageId, isNull);
    });

    test('追加取得ではbeforeMessageIdをそのまま伝播する', () async {
      final repository = FakeChatRepository(result: const []);
      final useCase = ListPartyMessagesUseCase(repository);

      await useCase.execute(
        partyId: 'party-1',
        currentUserId: 'user-1',
        limit: 20,
        beforeMessageId: 'message-10',
      );

      expect(repository.callCount, 1);
      expect(repository.lastLimit, 20);
      expect(repository.lastBeforeMessageId, 'message-10');
    });
  });
}

final class FakeChatRepository implements ChatRepository {
  FakeChatRepository({required this.result});

  final List<ChatMessage> result;

  int callCount = 0;
  String? lastPartyId;
  String? lastCurrentUserId;
  int? lastLimit;
  String? lastBeforeMessageId;

  @override
  Future<List<ChatMessage>> listPartyMessages({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  }) async {
    callCount += 1;
    lastPartyId = partyId;
    lastCurrentUserId = currentUserId;
    lastLimit = limit;
    lastBeforeMessageId = beforeMessageId;
    return result;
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
    throw UnimplementedError('watchMyMessageEvents is not used in this test');
  }
}
