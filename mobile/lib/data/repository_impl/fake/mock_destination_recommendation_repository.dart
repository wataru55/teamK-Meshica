import 'package:meshica_mobile_app/data/repository_impl/fake/mock_chat_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/destination_recommendation_repository.dart';

/// モック起動で使う目的地レコメンド Repository です。
final class MockDestinationRecommendationRepository
    implements DestinationRecommendationRepository {
  const MockDestinationRecommendationRepository({
    MockChatRepository? chatRepository,
  }) : _chatRepository = chatRepository;

  final MockChatRepository? _chatRepository;

  @override
  Stream<DestinationRecommendationOutcome> requestDestinationRecommendation({
    required String partyId,
  }) async* {
    await Future<void>.delayed(mockRepositoryLatency);
    _chatRepository?.addBotMessage(
      partyId: partyId,
      content: 'リクエストを受け付けました。おすすめのランチ先を探しています。',
    );

    await Future<void>.delayed(mockRepositoryLatency);
    _chatRepository?.addBotMessage(
      partyId: partyId,
      content: '3件の飲食店が見つかりました。',
    );
    _chatRepository?.addBotMessage(
      partyId: partyId,
      content: 'https://www.google.com/maps/place/mock-lunch-1',
    );
    _chatRepository?.addBotMessage(
      partyId: partyId,
      content: 'https://www.google.com/maps/place/mock-lunch-2',
    );
    _chatRepository?.addBotMessage(
      partyId: partyId,
      content: 'https://www.google.com/maps/place/mock-lunch-3',
    );

    yield DestinationRecommendationOutcome.succeeded;
  }
}
