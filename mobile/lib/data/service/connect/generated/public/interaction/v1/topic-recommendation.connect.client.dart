//
//  Generated code. Do not modify.
//  source: public/interaction/v1/topic-recommendation.proto
//

import "package:connectrpc/connect.dart" as connect;
import "topic-recommendation.pb.dart"
    as publicinteractionv1topic_recommendation;
import "topic-recommendation.connect.spec.dart" as specs;

extension type TopicRecommendationServiceClient(connect.Transport _transport) {
  Stream<
    publicinteractionv1topic_recommendation.RequestTopicRecommendationResponse
  >
  requestTopicRecommendation(
    publicinteractionv1topic_recommendation.RequestTopicRecommendationRequest
    input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).server(
      specs.TopicRecommendationService.requestTopicRecommendation,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
