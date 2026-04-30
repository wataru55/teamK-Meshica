import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.connect.client.dart'
    as matchmaking_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';

/// 生成済み `MatchmakingServiceClient` を使うマッチメイキング API service 実装です。
class ConnectMatchmakingApiService implements MatchmakingApiService {
  const ConnectMatchmakingApiService({
    required matchmaking_connect.MatchmakingServiceClient unaryClient,
    required matchmaking_connect.MatchmakingServiceClient streamingClient,
  }) : _unaryClient = unaryClient,
       _streamingClient = streamingClient;

  final matchmaking_connect.MatchmakingServiceClient _unaryClient;
  final matchmaking_connect.MatchmakingServiceClient _streamingClient;

  @override
  Future<GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
    GetMyMatchmakingStatusRequest request,
  ) {
    return _unaryClient.getMyMatchmakingStatus(request);
  }

  @override
  Stream<SubscribeMyMatchmakingStatusResponse> subscribeMyMatchmakingStatus(
    SubscribeMyMatchmakingStatusRequest request, {
    connect.AbortSignal? signal,
  }) {
    return _streamingClient.subscribeMyMatchmakingStatus(
      request,
      signal: signal,
    );
  }

  @override
  Future<CreateMyInviteCodeResponse> createMyInviteCode(
    CreateMyInviteCodeRequest request,
  ) {
    return _unaryClient.createMyInviteCode(request);
  }

  @override
  Future<CreateBuddyByInviteCodeResponse> createBuddyByInviteCode(
    CreateBuddyByInviteCodeRequest request,
  ) {
    return _unaryClient.createBuddyByInviteCode(request);
  }

  @override
  Future<DeleteMyBuddyResponse> deleteMyBuddy(DeleteMyBuddyRequest request) {
    return _unaryClient.deleteMyBuddy(request);
  }
}
