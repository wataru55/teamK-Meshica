import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/fetch_my_activity_status_use_case.dart';

void main() {
  group('正常系', () {
    test('Repositoryの戻り値をそのまま返す', () async {
      final repository = FakeUserActivityStatusRepository(
        result: const UserActivityStatus(
          matchmakingStatus: MatchmakingStatus.waiting,
        ),
      );
      final useCase = FetchMyActivityStatusUseCase(repository);

      final result = await useCase.execute();

      expect(
        result,
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.waiting),
      );
      expect(repository.callCount, 1);
    });
  });
}

final class FakeUserActivityStatusRepository
    implements UserActivityStatusRepository {
  FakeUserActivityStatusRepository({required this.result});

  final UserActivityStatus result;
  int callCount = 0;

  @override
  Future<UserActivityStatus> getMyActivityStatus() async {
    callCount += 1;
    return result;
  }

  @override
  Stream<UserActivityStatus> watchMyActivityStatus() {
    throw UnimplementedError('watchMyActivityStatus is not used in this test');
  }

  @override
  Stream<MyBuddy> watchMyBuddy() {
    throw UnimplementedError('watchMyBuddy is not used in this test');
  }
}
