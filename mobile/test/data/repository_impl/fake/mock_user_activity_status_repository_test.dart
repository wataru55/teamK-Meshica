import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_user_activity_status_repository.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';

void main() {
  group('正常系', () {
    test('モックは未参加状態の活動情報を返す', () async {
      final repository = MockUserActivityStatusRepository();

      final status = await repository.getMyActivityStatus();

      expect(
        status,
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
    });
  });
}
