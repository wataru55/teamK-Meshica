import 'package:meshica_mobile_app/data/repository_impl/fake/mock_chat_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/topic_recommendation_outcome.dart';
import 'package:meshica_mobile_app/domain/repository_interface/topic_recommendation_repository.dart';

/// モック起動で使う話題レコメンド Repository です。
final class MockTopicRecommendationRepository
    implements TopicRecommendationRepository {
  const MockTopicRecommendationRepository({MockChatRepository? chatRepository})
    : _chatRepository = chatRepository;

  final MockChatRepository? _chatRepository;

  @override
  Stream<TopicRecommendationOutcome> requestTopicRecommendation({
    required String partyId,
  }) async* {
    await Future<void>.delayed(mockRepositoryLatency);
    _chatRepository?.addBotMessage(
      partyId: partyId,
      content: 'リクエストを受け付けました。会話のきっかけになる話題を考えています。',
    );

    await Future<void>.delayed(mockRepositoryLatency);
    _chatRepository?.addBotMessage(
      partyId: partyId,
      content: '今日の話題: 最近ハマっているランチや社内で気になっている取り組みについて話してみませんか？',
    );

    yield TopicRecommendationOutcome.succeeded;
  }
}
