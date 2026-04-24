import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';

void main() {
  group('正常系', () {
    test('モックは待機人数つきの集計値streamを返す', () async {
      final lastUpdatedAt = DateTime.utc(2026, 4, 23);
      final repository = MockOverallMatchingStatusRepository();

      final status = await repository.watchOverallMatchingStatus().first;

      expect(
        status,
        OverallMatchingStatus(
          waitingUserCount: 248,
          lastUpdatedAt: lastUpdatedAt,
        ),
      );
    });
  });
}
