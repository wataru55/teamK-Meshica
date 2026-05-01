import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/destination_recommendation_repository.dart';

/// チャット画面から目的地レコメンドを要求する use case です。
final class RequestDestinationRecommendationUseCase {
  const RequestDestinationRecommendationUseCase(this._repository);

  final DestinationRecommendationRepository _repository;

  /// 指定した [partyId] に目的地レコメンドを要求します。
  Stream<DestinationRecommendationOutcome> execute({
    required String partyId,
  }) {
    return _repository.requestDestinationRecommendation(partyId: partyId);
  }
}
