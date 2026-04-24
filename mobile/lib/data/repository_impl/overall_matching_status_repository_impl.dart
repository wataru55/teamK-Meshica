import 'package:meshica_mobile_app/data/repository_impl/overall_matching_status_repository_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/service/overall_matching_status_api_service.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';

/// 待機人数 API を domain 契約へ変換する Repository 実装です。
final class OverallMatchingStatusRepositoryImpl
    implements OverallMatchingStatusRepository {
  const OverallMatchingStatusRepositoryImpl(this._apiService);

  final OverallMatchingStatusApiService _apiService;

  @override
  Stream<OverallMatchingStatus> watchOverallMatchingStatus() async* {
    late final Stream<matchmaking_pb.SubscribeWaitingUserCountResponse>
    responseStream;

    try {
      responseStream = _apiService.subscribeWaitingUserCount(
        matchmaking_pb.SubscribeWaitingUserCountRequest(),
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }

    try {
      await for (final response in responseStream) {
        yield response.toOverallMatchingStatus();
      }
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }
}
