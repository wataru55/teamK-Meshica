//
//  Generated code. Do not modify.
//  source: public/interaction/v1/destination-recommendation.proto
//

import "package:connectrpc/connect.dart" as connect;
import "destination-recommendation.pb.dart" as publicinteractionv1destination-recommendation;
import "destination-recommendation.connect.spec.dart" as specs;

extension type DestinationRecommendationServiceClient (connect.Transport _transport) {
  Stream<publicinteractionv1destination-recommendation.RequestDestinationRecommendationResponse> requestDestinationRecommendation(
    publicinteractionv1destination-recommendation.RequestDestinationRecommendationRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).server(
      specs.DestinationRecommendationService.requestDestinationRecommendation,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
