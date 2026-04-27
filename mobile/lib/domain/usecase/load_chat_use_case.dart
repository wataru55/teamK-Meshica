import 'package:meshica_mobile_app/domain/model/chat_load_result.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';

/// チャット初期表示に必要な会話履歴と参加メンバーをまとめて取得する use case です。
final class LoadChatUseCase {
  const LoadChatUseCase(this._repository);

  final ChatRepository _repository;

  /// 指定した [partyId] に対する初期表示データを返します。
  Future<ChatLoadResult> execute({
    required String partyId,
    required String currentUserId,
    int limit = 50,
  }) async {
    late List<ChatMessage> messages;
    late List<ChatParticipant> participants;

    await Future.wait<void>([
      _repository
          .listPartyMessages(
            partyId: partyId,
            currentUserId: currentUserId,
            limit: limit,
          )
          .then((value) => messages = value),
      _repository
          .listPartyParticipants(partyId: partyId)
          .then((value) => participants = value),
    ]);

    return ChatLoadResult(messages: messages, participants: participants);
  }
}
