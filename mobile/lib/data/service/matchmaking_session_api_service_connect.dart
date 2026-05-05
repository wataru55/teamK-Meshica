import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.connect.client.dart'
    as matchmaking_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_session_api_service.dart';

/// 生成済み `MatchmakingServiceClient` を使う待機セッション API service 実装です。
class ConnectMatchmakingSessionApiService
    implements MatchmakingSessionApiService {
  const ConnectMatchmakingSessionApiService(this._client);

  final matchmaking_connect.MatchmakingServiceClient _client;

  @override
  Stream<StartMatchmakingResponse> startMatchmaking(
    StartMatchmakingV2Request request, {
    connect.AbortSignal? signal,
  }) {
    return _client.startMatchmakingV2(request, signal: signal);
  }

  @override
  Future<CancelMatchmakingResponse> cancelMatchmaking(
    CancelMatchmakingRequest request,
  ) {
    return _client.cancelMatchmaking(request);
  }
}
