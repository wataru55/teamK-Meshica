import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';

/// チャット関連 API の入出力を扱う service 契約です。
abstract interface class ChatApiService {
  /// 指定した party にメッセージを送信します。
  Future<SendPartyMessageResponse> sendPartyMessage(
    SendPartyMessageRequest request,
  );

  /// 指定した party の会話履歴を取得します。
  Future<ListPartyMessagesResponse> listPartyMessages(
    ListPartyMessagesRequest request,
  );

  /// 指定した party の参加者一覧を取得します。
  Future<ListPartyParticipantsResponse> listPartyParticipants(
    ListPartyParticipantsRequest request,
  );

  /// ログイン中ユーザー向けの新着メッセージ event を購読します。
  Stream<PartyMessageEvent> subscribeMyMessageEvents(
    SubscribeMyMessageEventsRequest request, {
    connect.AbortSignal? signal,
  });
}
