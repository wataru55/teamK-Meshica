import 'package:meshica_mobile_app/domain/model/topic_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/topic_recommendation_repository.dart';

/// チャット画面から話題レコメンドを要求する use case です。
final class RequestTopicRecommendationUseCase {
  const RequestTopicRecommendationUseCase(this._repository);

  final TopicRecommendationRepository _repository;

  /// 指定した [partyId] に話題レコメンドを要求します。
  Stream<TopicRecommendationOutcome> execute({required String partyId}) {
    return _repository.requestTopicRecommendation(partyId: partyId);
  }
}
