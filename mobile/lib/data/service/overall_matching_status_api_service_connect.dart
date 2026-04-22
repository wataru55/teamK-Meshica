import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.connect.client.dart'
    as matchmaking_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/overall_matching_status_api_service.dart';

/// 生成済み `MatchmakingServiceClient` を使う集計値 API service 実装です。
class ConnectOverallMatchingStatusApiService
    implements OverallMatchingStatusApiService {
  const ConnectOverallMatchingStatusApiService(this._client);

  final matchmaking_connect.MatchmakingServiceClient _client;

  @override
  Stream<SubscribeWaitingUserCountResponse> subscribeWaitingUserCount(
    SubscribeWaitingUserCountRequest request,
  ) {
    return _client.subscribeWaitingUserCount(request);
  }
}
