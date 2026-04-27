import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';

/// チャット画面で利用するデータ取得 / 送信の domain 契約です。
abstract interface class ChatRepository {
  /// 指定した [partyId] の会話履歴を UI 描画用の時系列順で返します。
  Future<List<ChatMessage>> listPartyMessages({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  });

  /// 指定した [partyId] の参加メンバー一覧を返します。
  Future<List<ChatParticipant>> listPartyParticipants({
    required String partyId,
  });

  /// 指定した [partyId] へメッセージを送信し、確定したメッセージを返します。
  Future<ChatMessage> sendPartyMessage({
    required String partyId,
    required String content,
    required String currentUserId,
  });

  /// ログイン中ユーザーが受け取る新着メッセージ event を購読します。
  ///
  /// 現在表示中の `partyId` への絞り込みは呼び出し元で行います。
  Stream<ChatMessage> watchMyMessageEvents({
    required String currentUserId,
  });
}
