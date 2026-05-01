import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';

/// 目的地レコメンド要求を扱う domain 契約です。
abstract interface class DestinationRecommendationRepository {
  /// 指定した [partyId] に目的地レコメンドを要求します。
  ///
  /// stream は `IN_PROGRESS` を外へ出さず、terminal outcome を 1 回だけ流して閉じます。
  Stream<DestinationRecommendationOutcome> requestDestinationRecommendation({
    required String partyId,
  });
}
