import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/get_matched_party_use_case.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'get_matched_party_use_case_test.mocks.dart';

@GenerateNiceMocks([MockSpec<MatchmakingSessionRepository>()])
void main() {
  group('正常系', () {
    test('partyId をそのまま渡して MatchedParty を返す', () async {
      final repository = MockMatchmakingSessionRepository();
      final useCase = GetMatchedPartyUseCase(repository);
      const matchedParty = MatchedParty(
        partyId: 'party-1',
        participants: [
          MatchedPartyParticipant(
            userId: 'user-1',
            name: 'Taro',
          ),
        ],
      );

      when(
        repository.getMatchedParty(partyId: 'party-1'),
      ).thenAnswer((_) async => matchedParty);

      final result = await useCase.execute(partyId: 'party-1');

      expect(result, matchedParty);
      verify(repository.getMatchedParty(partyId: 'party-1')).called(1);
      verifyNoMoreInteractions(repository);
    });
  });

  group('異常系', () {
    test('repository の例外を握り潰さない', () async {
      final repository = MockMatchmakingSessionRepository();
      final useCase = GetMatchedPartyUseCase(repository);

      when(repository.getMatchedParty(partyId: 'party-404')).thenAnswer(
        (_) => Future<MatchedParty>.error(StateError('party not found')),
      );

      await expectLater(
        useCase.execute(partyId: 'party-404'),
        throwsA(isA<StateError>()),
      );
      verify(repository.getMatchedParty(partyId: 'party-404')).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
