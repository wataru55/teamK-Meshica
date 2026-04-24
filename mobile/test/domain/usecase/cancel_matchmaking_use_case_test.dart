import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/cancel_matchmaking_use_case.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'cancel_matchmaking_use_case_test.mocks.dart';

@GenerateNiceMocks([MockSpec<MatchmakingSessionRepository>()])
void main() {
  group('正常系', () {
    test('repository の cancelMatchmaking を 1 回だけ呼ぶ', () async {
      final repository = MockMatchmakingSessionRepository();
      final useCase = CancelMatchmakingUseCase(repository);

      when(repository.cancelMatchmaking()).thenAnswer((_) async {});

      await useCase.execute();

      verify(repository.cancelMatchmaking()).called(1);
      verifyNoMoreInteractions(repository);
    });
  });

  group('異常系', () {
    test('repository の例外を握り潰さない', () async {
      final repository = MockMatchmakingSessionRepository();
      final useCase = CancelMatchmakingUseCase(repository);

      when(repository.cancelMatchmaking()).thenAnswer(
        (_) => Future<void>.error(StateError('cancel failed')),
      );

      await expectLater(useCase.execute(), throwsA(isA<StateError>()));

      verify(repository.cancelMatchmaking()).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
