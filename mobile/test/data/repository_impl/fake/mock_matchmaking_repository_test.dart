import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_matchmaking_repository.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';

void main() {
  group('正常系', () {
    test('モックは待機中状態を返す', () async {
      final repository = MockMatchmakingRepository();

      final status = await repository.getMyMatchmakingStatus();

      expect(status, MatchmakingStatus.waiting);
    });
  });
}
