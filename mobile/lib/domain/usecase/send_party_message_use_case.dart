import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';

/// チャットメッセージ送信を扱う use case です。
final class SendPartyMessageUseCase {
  const SendPartyMessageUseCase(this._repository);

  final ChatRepository _repository;

  /// 指定した [partyId] へメッセージを送信します。
  Future<ChatMessage> execute({
    required String partyId,
    required String content,
    required String currentUserId,
  }) {
    return _repository.sendPartyMessage(
      partyId: partyId,
      content: content,
      currentUserId: currentUserId,
    );
  }
}
