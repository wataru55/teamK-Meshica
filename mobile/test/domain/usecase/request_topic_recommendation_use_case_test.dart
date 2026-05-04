import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/topic_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/topic_recommendation_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/request_topic_recommendation_use_case.dart';

void main() {
  group('正常系', () {
    test('partyIdをそのままRepositoryへ渡してterminal outcome streamを返す', () async {
      final repository = FakeTopicRecommendationRepository(
        outcomes: const [TopicRecommendationOutcome.succeeded],
      );
      final useCase = RequestTopicRecommendationUseCase(repository);

      final outcomes = await useCase.execute(partyId: 'party-1').toList();

      expect(outcomes, [TopicRecommendationOutcome.succeeded]);
      expect(repository.callCount, 1);
      expect(repository.lastPartyId, 'party-1');
    });
  });
}

final class FakeTopicRecommendationRepository
    implements TopicRecommendationRepository {
  FakeTopicRecommendationRepository({required this.outcomes});

  final List<TopicRecommendationOutcome> outcomes;

  int callCount = 0;
  String? lastPartyId;

  @override
  Stream<TopicRecommendationOutcome> requestTopicRecommendation({
    required String partyId,
  }) {
    callCount += 1;
    lastPartyId = partyId;
    return Stream<TopicRecommendationOutcome>.fromIterable(outcomes);
  }
}
