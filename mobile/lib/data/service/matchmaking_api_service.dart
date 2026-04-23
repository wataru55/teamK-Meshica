import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';

/// ホーム画面で使うマッチメイキング状態取得 API の service 契約です。
abstract interface class MatchmakingApiService {
  /// ログイン中ユーザーの現在のマッチメイキング状態を取得します。
  Future<GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
    GetMyMatchmakingStatusRequest request,
  );
}
