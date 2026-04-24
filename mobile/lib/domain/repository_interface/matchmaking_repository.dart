import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';

/// マッチメイキング状態取得の domain 契約です。
abstract interface class MatchmakingRepository {
  /// ログイン中ユーザーの現在のマッチメイキング状態を返します。
  Future<MatchmakingStatus> getMyMatchmakingStatus();
}
