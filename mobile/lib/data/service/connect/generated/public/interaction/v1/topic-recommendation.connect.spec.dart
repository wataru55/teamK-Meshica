//
//  Generated code. Do not modify.
//  source: public/interaction/v1/topic-recommendation.proto
//

import "package:connectrpc/connect.dart" as connect;
import "topic-recommendation.pb.dart"
    as publicinteractionv1topic_recommendation;

abstract final class TopicRecommendationService {
  /// Fully-qualified name of the TopicRecommendationService service.
  static const name = 'public.interaction.v1.TopicRecommendationService';

  static const requestTopicRecommendation = connect.Spec(
    '/$name/RequestTopicRecommendation',
    connect.StreamType.server,
    publicinteractionv1topic_recommendation
        .RequestTopicRecommendationRequest
        .new,
    publicinteractionv1topic_recommendation
        .RequestTopicRecommendationResponse
        .new,
  );
}
