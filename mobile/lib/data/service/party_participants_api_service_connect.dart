import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.connect.client.dart'
    as interaction_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/service/party_participants_api_service.dart';

/// 生成済み `InteractionServiceClient` を使うパーティ参加者 API service 実装です。
class ConnectPartyParticipantsApiService
    implements PartyParticipantsApiService {
  const ConnectPartyParticipantsApiService(this._client);

  final interaction_connect.InteractionServiceClient _client;

  @override
  Future<ListPartyParticipantsResponse> listPartyParticipants(
    ListPartyParticipantsRequest request,
  ) {
    return _client.listPartyParticipants(request);
  }
}
