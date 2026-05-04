import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/topic-recommendation.connect.client.dart'
    as topic_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/topic-recommendation.pb.dart'
    as topic_pb;
import 'package:meshica_mobile_app/data/service/topic_recommendation_api_service.dart';

/// 生成済み `TopicRecommendationServiceClient` を使う話題レコメンド API service 実装です。
class ConnectTopicRecommendationApiService
    implements TopicRecommendationApiService {
  const ConnectTopicRecommendationApiService(this._client);

  final topic_connect.TopicRecommendationServiceClient _client;

  @override
  Stream<topic_pb.RequestTopicRecommendationResponse>
  requestTopicRecommendation(
    topic_pb.RequestTopicRecommendationRequest request, {
    connect.AbortSignal? signal,
  }) {
    return _client.requestTopicRecommendation(request, signal: signal);
  }
}
