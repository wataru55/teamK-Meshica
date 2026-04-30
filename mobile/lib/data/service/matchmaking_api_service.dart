import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';

/// マッチメイキングとバディ関連 API の service 契約です。
abstract interface class MatchmakingApiService {
  /// ログイン中ユーザーの現在のマッチメイキング状態を取得します。
  Future<GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
    GetMyMatchmakingStatusRequest request,
  );

  /// ログイン中ユーザーのマッチメイキング状態更新を購読します。
  Stream<SubscribeMyMatchmakingStatusResponse> subscribeMyMatchmakingStatus(
    SubscribeMyMatchmakingStatusRequest request, {
    connect.AbortSignal? signal,
  });

  /// ログイン中ユーザーのバディ招待コードを発行します。
  Future<CreateMyInviteCodeResponse> createMyInviteCode(
    CreateMyInviteCodeRequest request,
  );

  /// 招待コードからバディを作成します。
  Future<CreateBuddyByInviteCodeResponse> createBuddyByInviteCode(
    CreateBuddyByInviteCodeRequest request,
  );

  /// ログイン中ユーザーのバディを解除します。
  Future<DeleteMyBuddyResponse> deleteMyBuddy(DeleteMyBuddyRequest request);
}
