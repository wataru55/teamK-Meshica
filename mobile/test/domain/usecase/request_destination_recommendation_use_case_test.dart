import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/destination_recommendation_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/request_destination_recommendation_use_case.dart';

void main() {
  group('正常系', () {
    test('partyIdをそのままRepositoryへ渡してterminal outcome streamを返す', () async {
      final repository = FakeDestinationRecommendationRepository(
        outcomes: const [DestinationRecommendationOutcome.succeeded],
      );
      final useCase = RequestDestinationRecommendationUseCase(repository);

      final outcomes = await useCase.execute(partyId: 'party-1').toList();

      expect(outcomes, [DestinationRecommendationOutcome.succeeded]);
      expect(repository.callCount, 1);
      expect(repository.lastPartyId, 'party-1');
    });
  });
}

final class FakeDestinationRecommendationRepository
    implements DestinationRecommendationRepository {
  FakeDestinationRecommendationRepository({required this.outcomes});

  final List<DestinationRecommendationOutcome> outcomes;

  int callCount = 0;
  String? lastPartyId;

  @override
  Stream<DestinationRecommendationOutcome> requestDestinationRecommendation({
    required String partyId,
  }) {
    callCount += 1;
    lastPartyId = partyId;
    return Stream<DestinationRecommendationOutcome>.fromIterable(outcomes);
  }
}
