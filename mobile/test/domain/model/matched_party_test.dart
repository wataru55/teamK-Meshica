import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';

void main() {
  group('正常系', () {
    test('同じ値の MatchedParty は等価比較で一致する', () {
      const participant = MatchedPartyParticipant(
        userId: 'user-1',
        name: 'Taro',
        avatarImageUrl: '/avatars/taro.png',
      );
      const left = MatchedParty(
        partyId: 'party-1',
        participants: [participant],
      );
      const right = MatchedParty(
        partyId: 'party-1',
        participants: [participant],
      );

      expect(left, right);
    });

    test('avatarImageUrl 未設定を null で表現できる', () {
      const participant = MatchedPartyParticipant(
        userId: 'user-2',
        name: 'Hanako',
      );

      expect(participant.avatarImageUrl, isNull);
    });
  });
}
