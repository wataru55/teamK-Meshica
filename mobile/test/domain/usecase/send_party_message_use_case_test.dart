import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/send_party_message_use_case.dart';

void main() {
  group('正常系', () {
    test('引数をそのままRepositoryへ渡して送信結果を返す', () async {
      final sentMessage = ChatMessage(
        messageId: 'message-1',
        partyId: 'party-1',
        senderId: 'user-1',
        content: 'ランチ行きましょう',
        sentAt: DateTime.utc(2026, 4, 24, 4, 0),
        lastUpdatedAt: DateTime.utc(2026, 4, 24, 4, 0),
        isMine: true,
      );
      final repository = FakeChatRepository(result: sentMessage);
      final useCase = SendPartyMessageUseCase(repository);

      final result = await useCase.execute(
        partyId: 'party-1',
        content: 'ランチ行きましょう',
        currentUserId: 'user-1',
      );

      expect(result, sentMessage);
      expect(repository.callCount, 1);
      expect(repository.lastPartyId, 'party-1');
      expect(repository.lastContent, 'ランチ行きましょう');
      expect(repository.lastCurrentUserId, 'user-1');
    });
  });
}

final class FakeChatRepository implements ChatRepository {
  FakeChatRepository({required this.result});

  final ChatMessage result;

  int callCount = 0;
  String? lastPartyId;
  String? lastContent;
  String? lastCurrentUserId;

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
  }) async {
    callCount += 1;
    lastPartyId = partyId;
    lastContent = content;
    lastCurrentUserId = currentUserId;
    return result;
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({required String currentUserId}) {
    throw UnimplementedError('watchMyMessageEvents is not used in this test');
  }
}
