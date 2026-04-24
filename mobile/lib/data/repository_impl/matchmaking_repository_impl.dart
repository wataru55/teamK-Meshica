import 'package:meshica_mobile_app/data/repository_impl/matchmaking_repository_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_repository.dart';

/// マッチメイキング API を domain 契約へ変換する Repository 実装です。
final class MatchmakingRepositoryImpl implements MatchmakingRepository {
  const MatchmakingRepositoryImpl(this._apiService);

  final MatchmakingApiService _apiService;

  @override
  Future<MatchmakingStatus> getMyMatchmakingStatus() async {
    try {
      final response = await _apiService.getMyMatchmakingStatus(
        matchmaking_pb.GetMyMatchmakingStatusRequest(),
      );

      return response.status.toDomain();
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }
}
