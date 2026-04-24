import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/user_activity_status_repository_impl.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_repository.dart';

void main() {
  group('正常系', () {
    test('MatchmakingRepository の結果を UserActivityStatus へ詰め替える', () async {
      final repository = UserActivityStatusRepositoryImpl(
        FakeMatchmakingRepository(
          getMyMatchmakingStatusHandler: () async => MatchmakingStatus.waiting,
        ),
      );

      final status = await repository.getMyActivityStatus();

      expect(
        status,
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.waiting),
      );
    });
  });

  group('異常系', () {
    test('下位 Repository の AppException をそのまま伝播する', () async {
      final repository = UserActivityStatusRepositoryImpl(
        FakeMatchmakingRepository(
          getMyMatchmakingStatusHandler: () async =>
              throw const NetworkException(message: 'offline'),
        ),
      );

      await expectLater(
        repository.getMyActivityStatus(),
        throwsA(
          isA<NetworkException>().having(
            (exception) => exception.message,
            'message',
            'offline',
          ),
        ),
      );
    });
  });
}

final class FakeMatchmakingRepository implements MatchmakingRepository {
  FakeMatchmakingRepository({this.getMyMatchmakingStatusHandler});

  final Future<MatchmakingStatus> Function()? getMyMatchmakingStatusHandler;

  @override
  Future<MatchmakingStatus> getMyMatchmakingStatus() {
    final handler = getMyMatchmakingStatusHandler;
    if (handler == null) {
      throw UnimplementedError('getMyMatchmakingStatusHandler is not set');
    }

    return handler();
  }
}
