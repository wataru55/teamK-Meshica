import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_chat_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_topic_recommendation_repository.dart';
import 'package:meshica_mobile_app/domain/model/topic_recommendation_outcome.dart';

void main() {
  group('MockTopicRecommendationRepository', () {
    test('完了時にbot相当メッセージをチャットstreamへ流す', () async {
      final chatRepository = MockChatRepository();
      final repository = MockTopicRecommendationRepository(
        chatRepository: chatRepository,
      );
      final messageEvents = chatRepository
          .watchMyMessageEvents(currentUserId: MockAppData.currentUserId)
          .take(2)
          .toList();

      final outcomes = await repository
          .requestTopicRecommendation(partyId: MockAppData.sampleGroupId)
          .toList();
      final messages = await messageEvents;

      expect(outcomes, [TopicRecommendationOutcome.succeeded]);
      expect(messages.map((message) => message.content), [
        'リクエストを受け付けました。会話のきっかけになる話題を考えています。',
        '今日の話題: 最近ハマっているランチや社内で気になっている取り組みについて話してみませんか？',
      ]);
    });
  });
}
