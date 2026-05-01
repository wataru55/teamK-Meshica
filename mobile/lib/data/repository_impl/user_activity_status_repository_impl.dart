import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/matchmaking_repository_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';

/// `MatchmakingService` の activity stream を domain 契約へ変換する Repository 実装です。
final class UserActivityStatusRepositoryImpl
    implements UserActivityStatusRepository {
  UserActivityStatusRepositoryImpl(this._apiService);

  final MatchmakingApiService _apiService;

  Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>?
  _sharedResponseStream;
  matchmaking_pb.SubscribeMyMatchmakingStatusResponse? _latestResponse;

  @override
  Future<UserActivityStatus> getMyActivityStatus() async {
    try {
      final response = await _apiService.getMyMatchmakingStatus(
        matchmaking_pb.GetMyMatchmakingStatusRequest(),
      );

      return UserActivityStatus(matchmakingStatus: response.status.toDomain());
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }

  @override
  Stream<UserActivityStatus> watchMyActivityStatus() async* {
    var lastValidBuddy = const MyBuddy.none();

    await for (final response in _myMatchmakingStatusResponseStream) {
      final matchmakingStatus = response.status.toDomain();

      try {
        lastValidBuddy = response.toMyBuddy();
      } on ValidationException {
        // バディ契約不整合は watchMyBuddy 側の view-local error として扱う。
      } on Exception catch (e, st) {
        yield* Stream<UserActivityStatus>.error(
          mapRepositoryException(e, st),
          st,
        );
        continue;
      }

      yield UserActivityStatus(
        matchmakingStatus: matchmakingStatus,
        myBuddy: lastValidBuddy,
      );
    }
  }

  @override
  Stream<MyBuddy> watchMyBuddy() async* {
    await for (final response in _myMatchmakingStatusResponseStream) {
      try {
        yield response.toMyBuddy();
      } on Exception catch (e, st) {
        yield* Stream<MyBuddy>.error(mapRepositoryException(e, st), st);
      }
    }
  }

  Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
  get _myMatchmakingStatusResponseStream {
    final latestResponse = _latestResponse;
    final stream = _sharedResponseStream ??= _createSharedResponseStream();

    if (latestResponse == null) {
      return stream;
    }

    return _replayLatestThenWatch(latestResponse, stream);
  }

  Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
  _createSharedResponseStream() {
    late final Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
    stream;

    stream = _cacheLatestResponse().asBroadcastStream(
      onCancel: (subscription) {
        subscription.cancel();
        if (identical(_sharedResponseStream, stream)) {
          _sharedResponseStream = null;
          _latestResponse = null;
        }
      },
    );
    return stream;
  }

  Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
  _cacheLatestResponse() async* {
    try {
      await for (final response in _watchMyMatchmakingStatusResponse()) {
        _latestResponse = response;
        yield response;
      }
    } finally {
      _sharedResponseStream = null;
      _latestResponse = null;
    }
  }

  Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
  _replayLatestThenWatch(
    matchmaking_pb.SubscribeMyMatchmakingStatusResponse latestResponse,
    Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse> stream,
  ) async* {
    yield latestResponse;
    yield* stream;
  }

  Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
  _watchMyMatchmakingStatusResponse() async* {
    late final Stream<matchmaking_pb.SubscribeMyMatchmakingStatusResponse>
    responseStream;

    try {
      responseStream = _apiService.subscribeMyMatchmakingStatus(
        matchmaking_pb.SubscribeMyMatchmakingStatusRequest(),
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }

    try {
      await for (final response in responseStream) {
        yield response;
      }
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(mapRepositoryException(e, st), st);
    }
  }
}
