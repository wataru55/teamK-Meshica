import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/start_matchmaking_use_case.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'start_matchmaking_use_case_test.mocks.dart';

@GenerateNiceMocks([MockSpec<MatchmakingSessionRepository>()])
void main() {
  group('正常系', () {
    test('repository の stream をそのまま返す', () async {
      final repository = MockMatchmakingSessionRepository();
      final useCase = StartMatchmakingUseCase(repository);

      when(
        repository.startMatchmaking(_deviceLocation),
      ).thenAnswer((_) => Stream<String>.value('party-1'));

      await expectLater(
        useCase.execute(_deviceLocation),
        emitsInOrder(<dynamic>['party-1', emitsDone]),
      );
      verify(repository.startMatchmaking(_deviceLocation)).called(1);
      verifyNoMoreInteractions(repository);
    });
  });

  group('異常系', () {
    test('repository の stream error を握り潰さない', () async {
      final repository = MockMatchmakingSessionRepository();
      final useCase = StartMatchmakingUseCase(repository);

      when(repository.startMatchmaking(_deviceLocation)).thenAnswer(
        (_) => Stream<String>.error(StateError('start failed')),
      );

      await expectLater(
        useCase.execute(_deviceLocation),
        emitsError(isA<StateError>()),
      );
      verify(repository.startMatchmaking(_deviceLocation)).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}

const _deviceLocation = DeviceLocation(
  latitude: 35.681236,
  longitude: 139.767125,
);
