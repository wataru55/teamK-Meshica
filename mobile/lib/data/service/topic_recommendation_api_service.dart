import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/topic-recommendation.pb.dart'
    as topic_pb;

/// 話題レコメンド API の入出力を扱う service 契約です。
abstract interface class TopicRecommendationApiService {
  /// 指定した party に話題レコメンドを要求します。
  Stream<topic_pb.RequestTopicRecommendationResponse>
  requestTopicRecommendation(
    topic_pb.RequestTopicRecommendationRequest request, {
    connect.AbortSignal? signal,
  });
}
