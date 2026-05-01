import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/destination-recommendation.pb.dart'
    as destination_pb;

/// 目的地レコメンド API の入出力を扱う service 契約です。
abstract interface class DestinationRecommendationApiService {
  /// 指定した party に目的地レコメンドを要求します。
  Stream<destination_pb.RequestDestinationRecommendationResponse>
  requestDestinationRecommendation(
    destination_pb.RequestDestinationRecommendationRequest request, {
    connect.AbortSignal? signal,
  });
}
