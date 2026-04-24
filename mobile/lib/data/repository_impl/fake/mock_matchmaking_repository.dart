import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_repository.dart';

final class MockMatchmakingRepository implements MatchmakingRepository {
  @override
  Future<MatchmakingStatus> getMyMatchmakingStatus() async {
    await Future<void>.delayed(mockRepositoryLatency);
    // throw Exception(
    //   'MockMatchmakingRepository.getMyMatchmakingStatus is not implemented yet.',
    // );
    return MatchmakingStatus.waiting;
  }
}
