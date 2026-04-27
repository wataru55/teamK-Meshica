import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/watch_my_message_events_use_case.dart';

void main() {
  group('正常系', () {
    test('Repositoryの戻り値streamをそのまま返す', () async {
      final repository = FakeChatRepository(
        result: [
          ChatMessage(
            messageId: 'message-1',
            partyId: 'party-1',
            senderId: 'user-2',
            content: 'よろしくお願いします',
            sentAt: DateTime.utc(2026, 4, 24, 5, 0),
            lastUpdatedAt: DateTime.utc(2026, 4, 24, 5, 0),
            isMine: false,
          ),
        ],
      );
      final useCase = WatchMyMessageEventsUseCase(repository);

      await expectLater(
        useCase.execute(currentUserId: 'user-1'),
        emitsInOrder([
          ChatMessage(
            messageId: 'message-1',
            partyId: 'party-1',
            senderId: 'user-2',
            content: 'よろしくお願いします',
            sentAt: DateTime.utc(2026, 4, 24, 5, 0),
            lastUpdatedAt: DateTime.utc(2026, 4, 24, 5, 0),
            isMine: false,
          ),
          emitsDone,
        ]),
      );
      expect(repository.callCount, 1);
      expect(repository.lastCurrentUserId, 'user-1');
    });
  });
}

final class FakeChatRepository implements ChatRepository {
  FakeChatRepository({required this.result});

  final List<ChatMessage> result;

  int callCount = 0;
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
  }) {
    throw UnimplementedError('sendPartyMessage is not used in this test');
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({
    required String currentUserId,
  }) async* {
    callCount += 1;
    lastCurrentUserId = currentUserId;

    for (final value in result) {
      yield value;
    }
  }
}
