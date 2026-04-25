import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_matchmaking_session_repository.dart';

void main() {
  group('MockMatchmakingSessionRepository', () {
    test('startMatchmakingでサンプルのpartyIdを返す', () async {
      final repository = MockMatchmakingSessionRepository();

      final partyId = await repository.startMatchmaking().single;

      expect(partyId, MockAppData.sampleGroupId);
    });

    test('cancelMatchmaking後は待機中のemitを抑止する', () async {
      final repository = MockMatchmakingSessionRepository();

      final eventsFuture = repository.startMatchmaking().toList();
      await repository.cancelMatchmaking();

      expect(await eventsFuture, isEmpty);
    });

    test('getMatchedPartyで固定の参加者一覧を返す', () async {
      final repository = MockMatchmakingSessionRepository();

      final matchedParty = await repository.getMatchedParty(partyId: 'party-9');

      expect(matchedParty.partyId, 'party-9');
      expect(matchedParty.participants, hasLength(4));
      expect(
        matchedParty.participants.first.userId,
        MockAppData.currentUserId,
      );
    });
  });
}
