import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.connect.client.dart'
    as matchmaking_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';

/// 生成済み `MatchmakingServiceClient` を使うマッチメイキング API service 実装です。
class ConnectMatchmakingApiService implements MatchmakingApiService {
  const ConnectMatchmakingApiService(this._client);

  final matchmaking_connect.MatchmakingServiceClient _client;

  @override
  Future<GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
    GetMyMatchmakingStatusRequest request,
  ) {
    return _client.getMyMatchmakingStatus(request);
  }
}
