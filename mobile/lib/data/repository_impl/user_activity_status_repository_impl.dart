import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';

final class UserActivityStatusRepositoryImpl
    implements UserActivityStatusRepository {
  const UserActivityStatusRepositoryImpl(this._matchmakingRepository);

  final MatchmakingRepository _matchmakingRepository;

  @override
  Future<UserActivityStatus> getMyActivityStatus() async {
    try {
      final matchmakingStatus = await _matchmakingRepository
          .getMyMatchmakingStatus();

      return UserActivityStatus(matchmakingStatus: matchmakingStatus);
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }
}
