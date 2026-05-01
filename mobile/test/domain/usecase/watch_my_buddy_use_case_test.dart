import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/watch_my_buddy_use_case.dart';

void main() {
  group('正常系', () {
    test('Repositoryの戻り値streamをそのまま返す', () async {
      final repository = FakeUserActivityStatusRepository(
        result: const [MyBuddy.none()],
      );
      final useCase = WatchMyBuddyUseCase(repository);

      await expectLater(
        useCase.execute(),
        emitsInOrder([const MyBuddy.none(), emitsDone]),
      );
      expect(repository.callCount, 1);
    });
  });
}

final class FakeUserActivityStatusRepository
    implements UserActivityStatusRepository {
  FakeUserActivityStatusRepository({required this.result});

  final List<MyBuddy> result;
  int callCount = 0;

  @override
  Future<UserActivityStatus> getMyActivityStatus() {
    throw UnimplementedError('getMyActivityStatus is not used in this test');
  }

  @override
  Stream<UserActivityStatus> watchMyActivityStatus() {
    throw UnimplementedError('watchMyActivityStatus is not used in this test');
  }

  @override
  Stream<MyBuddy> watchMyBuddy() async* {
    callCount += 1;
    for (final value in result) {
      yield value;
    }
  }
}
