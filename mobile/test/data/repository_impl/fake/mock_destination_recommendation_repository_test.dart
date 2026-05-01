import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_chat_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_destination_recommendation_repository.dart';
import 'package:meshica_mobile_app/domain/model/destination_recommendation_outcome.dart';

void main() {
  group('MockDestinationRecommendationRepository', () {
    test('完了時にbot相当メッセージをチャットstreamへ流す', () async {
      final chatRepository = MockChatRepository();
      final repository = MockDestinationRecommendationRepository(
        chatRepository: chatRepository,
      );
      final messageEvents = chatRepository
          .watchMyMessageEvents(currentUserId: MockAppData.currentUserId)
          .take(5)
          .toList();

      final outcomes = await repository
          .requestDestinationRecommendation(partyId: MockAppData.sampleGroupId)
          .toList();
      final messages = await messageEvents;

      expect(outcomes, [DestinationRecommendationOutcome.succeeded]);
      expect(messages.map((message) => message.content), [
        'リクエストを受け付けました。おすすめのランチ先を探しています。',
        '3件の飲食店が見つかりました。',
        'https://www.google.com/maps/place/mock-lunch-1',
        'https://www.google.com/maps/place/mock-lunch-2',
        'https://www.google.com/maps/place/mock-lunch-3',
      ]);
    });
  });
}
