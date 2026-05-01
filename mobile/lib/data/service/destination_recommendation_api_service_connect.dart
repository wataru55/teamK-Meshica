import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/destination-recommendation.connect.client.dart'
    as destination_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/destination-recommendation.pb.dart'
    as destination_pb;
import 'package:meshica_mobile_app/data/service/destination_recommendation_api_service.dart';

/// 生成済み `DestinationRecommendationServiceClient` を使う目的地レコメンド API service 実装です。
class ConnectDestinationRecommendationApiService
    implements DestinationRecommendationApiService {
  const ConnectDestinationRecommendationApiService(this._client);

  final destination_connect.DestinationRecommendationServiceClient _client;

  @override
  Stream<destination_pb.RequestDestinationRecommendationResponse>
  requestDestinationRecommendation(
    destination_pb.RequestDestinationRecommendationRequest request, {
    connect.AbortSignal? signal,
  }) {
    return _client.requestDestinationRecommendation(request, signal: signal);
  }
}
