import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/fetch_overall_matching_status_use_case.dart';

void main() {
  group('正常系', () {
    test('Repositoryの戻り値streamをそのまま返す', () async {
      final lastUpdatedAt = DateTime.utc(2026, 4, 23);
      final repository = FakeOverallMatchingStatusRepository(
        result: [
          OverallMatchingStatus(
            waitingUserCount: 248,
            lastUpdatedAt: lastUpdatedAt,
          ),
        ],
      );
      final useCase = FetchOverallMatchingStatusUseCase(repository);

      await expectLater(
        useCase.execute(),
        emitsInOrder([
          OverallMatchingStatus(
            waitingUserCount: 248,
            lastUpdatedAt: lastUpdatedAt,
          ),
          emitsDone,
        ]),
      );
      expect(repository.callCount, 1);
    });
  });
}

final class FakeOverallMatchingStatusRepository
    implements OverallMatchingStatusRepository {
  FakeOverallMatchingStatusRepository({required this.result});

  final List<OverallMatchingStatus> result;
  int callCount = 0;

  @override
  Stream<OverallMatchingStatus> watchOverallMatchingStatus() async* {
    callCount += 1;

    for (final value in result) {
      yield value;
    }
  }
}
