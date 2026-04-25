import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/extension/matchmaking_page_state_layout.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_state.dart';

void main() {
  group('正常系', () {
    test('4人 party では中央1人と周囲3人を配置する', () {
      final layout = MatchmakingPageState(
        currentUserId: 'user-1',
        participants: _participants.take(4).toList(growable: false),
      ).participantLayout;

      expect(layout.centerParticipant?.userId, 'user-1');
      expect(
        layout.surroundingParticipants.map((participant) => participant.userId),
        ['user-2', 'user-3', 'user-4'],
      );
    });

    test('5人 party では中央1人と周囲4人を backend 返却順のまま配置する', () {
      final layout = MatchmakingPageState(
        currentUserId: 'user-1',
        participants: _participants.take(5).toList(growable: false),
      ).participantLayout;

      expect(layout.centerParticipant?.userId, 'user-1');
      expect(
        layout.surroundingParticipants.map((participant) => participant.userId),
        ['user-2', 'user-3', 'user-4', 'user-5'],
      );
    });

    test('6人 party では中央1人と周囲5人を配置する', () {
      final layout = const MatchmakingPageState(
        currentUserId: 'user-1',
        participants: _participants,
      ).participantLayout;

      expect(layout.centerParticipant?.userId, 'user-1');
      expect(
        layout.surroundingParticipants.map((participant) => participant.userId),
        ['user-2', 'user-3', 'user-4', 'user-5', 'user-6'],
      );
    });
  });

  group('異常系', () {
    test('currentUserId 未解決時は中央 placeholder を維持し周囲に先頭から5人を並べる', () {
      final layout = const MatchmakingPageState(
        currentUserId: null,
        participants: _participants,
      ).participantLayout;

      expect(layout.centerParticipant, isNull);
      expect(
        layout.surroundingParticipants.map((participant) => participant.userId),
        ['user-2', 'user-3', 'user-1', 'user-4', 'user-5'],
      );
    });
  });
}

const _participants = [
  MatchedPartyParticipant(userId: 'user-2', name: 'Hanako'),
  MatchedPartyParticipant(userId: 'user-3', name: 'Jiro'),
  MatchedPartyParticipant(userId: 'user-1', name: 'Taro'),
  MatchedPartyParticipant(userId: 'user-4', name: 'Saburo'),
  MatchedPartyParticipant(userId: 'user-5', name: 'Shiro'),
  MatchedPartyParticipant(userId: 'user-6', name: 'Rokuro'),
];
