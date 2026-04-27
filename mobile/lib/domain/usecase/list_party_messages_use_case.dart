import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';

/// 指定した party の会話履歴を取得する use case です。
final class ListPartyMessagesUseCase {
  const ListPartyMessagesUseCase(this._repository);

  final ChatRepository _repository;

  /// 初回取得と追加取得の両方で利用する会話履歴を返します。
  Future<List<ChatMessage>> execute({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  }) {
    return _repository.listPartyMessages(
      partyId: partyId,
      currentUserId: currentUserId,
      limit: limit,
      beforeMessageId: beforeMessageId,
    );
  }
}
