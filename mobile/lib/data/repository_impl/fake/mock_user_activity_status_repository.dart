import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';

final class MockUserActivityStatusRepository
    implements UserActivityStatusRepository {
  @override
  Future<UserActivityStatus> getMyActivityStatus() async {
    await Future<void>.delayed(mockRepositoryLatency);
    return const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none);
  }

  @override
  Stream<UserActivityStatus> watchMyActivityStatus() async* {
    await Future<void>.delayed(mockRepositoryLatency);
    yield const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none);
  }

  @override
  Stream<MyBuddy> watchMyBuddy() async* {
    await Future<void>.delayed(mockRepositoryLatency);
    yield const MyBuddy.none();
  }
}
