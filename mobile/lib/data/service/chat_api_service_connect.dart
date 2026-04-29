import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/chat_api_service.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.connect.client.dart'
    as interaction_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';

/// 生成済み `InteractionServiceClient` を使うチャット API service 実装です。
class ConnectChatApiService implements ChatApiService {
  const ConnectChatApiService({
    required interaction_connect.InteractionServiceClient unaryClient,
    required interaction_connect.InteractionServiceClient streamingClient,
  }) : _unaryClient = unaryClient,
       _streamingClient = streamingClient;

  final interaction_connect.InteractionServiceClient _unaryClient;
  final interaction_connect.InteractionServiceClient _streamingClient;

  @override
  Future<SendPartyMessageResponse> sendPartyMessage(
    SendPartyMessageRequest request,
  ) {
    return _unaryClient.sendPartyMessage(request);
  }

  @override
  Future<ListPartyMessagesResponse> listPartyMessages(
    ListPartyMessagesRequest request,
  ) {
    return _unaryClient.listPartyMessages(request);
  }

  @override
  Future<ListPartyParticipantsResponse> listPartyParticipants(
    ListPartyParticipantsRequest request,
  ) {
    return _unaryClient.listPartyParticipants(request);
  }

  @override
  Stream<PartyMessageEvent> subscribeMyMessageEvents(
    SubscribeMyMessageEventsRequest request, {
    connect.AbortSignal? signal,
  }) {
    return _streamingClient.subscribeMyMessageEvents(request, signal: signal);
  }
}
