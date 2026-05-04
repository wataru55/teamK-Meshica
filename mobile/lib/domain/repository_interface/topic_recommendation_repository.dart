import 'package:meshica_mobile_app/domain/model/topic_recommendation_outcome.dart';

/// 話題レコメンド要求を扱う domain 契約です。
abstract interface class TopicRecommendationRepository {
  /// 指定した [partyId] に話題レコメンドを要求します。
  ///
  /// stream は `IN_PROGRESS` を外へ出さず、terminal outcome を 1 回だけ流して閉じます。
  Stream<TopicRecommendationOutcome> requestTopicRecommendation({
    required String partyId,
  });
}
