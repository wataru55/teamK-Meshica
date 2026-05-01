//
//  Generated code. Do not modify.
//  source: public/interaction/v1/destination-recommendation.proto
//

import "package:connectrpc/connect.dart" as connect;
import "destination-recommendation.pb.dart" as publicinteractionv1destination_recommendation;

abstract final class DestinationRecommendationService {
  /// Fully-qualified name of the DestinationRecommendationService service.
  static const name = 'public.interaction.v1.DestinationRecommendationService';

  static const requestDestinationRecommendation = connect.Spec(
    '/$name/RequestDestinationRecommendation',
    connect.StreamType.server,
    publicinteractionv1destination_recommendation.RequestDestinationRecommendationRequest.new,
    publicinteractionv1destination_recommendation.RequestDestinationRecommendationResponse.new,
  );
}
